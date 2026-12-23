import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'shared_content.dart';

export 'shared_content.dart';

/// The web version: the server does the background sync (`githeft serve
/// -sync-every`) and owns the folders.
class Device {
  static bool get isAndroid => false;
  static bool get isLinux => false;
  static bool get isWeb => true;

  /// Folders can be opened by path (on the server).
  static bool get canOpenFolders => true;

  static Future<SharedContent?> takeShare() async => null;
  static void onShared(void Function(SharedContent) handler) {}

  /// Reminders ring on Android only.
  static bool get remindersSupported => false;
  static Future<void> refreshReminders() async {}
  static Future<void> askForNotifications() async {}
  static Future<(String, String)?> takeOpenNote() async => null;
  static void onOpenNote(void Function(String notebook, String path) handler) {}

  /// What another app shared with the installed web app: the server keeps
  /// it and opens the app with ?share=<id>, which is taken off the address
  /// so a reload does not ask again.
  static String? takeShareId() {
    final id = Uri.base.queryParameters['share'];
    if (id == null || id.isEmpty) return null;
    final rest = Map.of(Uri.base.queryParameters)..remove('share');
    final clean = rest.isEmpty ? Uri.base.replace(query: '') : Uri.base.replace(queryParameters: rest);
    web.window.history.replaceState(null, '', clean.toString().replaceFirst(RegExp(r'\?(?=#|$)'), ''));
    return id;
  }

  static bool get backgroundSyncSupported => false;
  static Future<void> scheduleBackgroundSync(int minutes) async {}

  static Future<bool> hasAllFilesAccess() async => true;
  static Future<void> requestAllFilesAccess() async {}
  static Future<String?> sharedStorageDir() async => null;
  static String? treeUriToPath(Uri uri, String storageDir) => null;

  static Future<Uint8List> readFile(String path) => throw UnsupportedError('no files on the web');

  /// Reading the clipboard's files takes a paste event on the web: see
  /// [onPasteFiles].
  static Future<List<(String, Uint8List)>> clipboardFiles() async => const [];

  /// Calls [handler] with files pasted into the page (screenshots, copied
  /// images), which handles them when it returns true; text is pasted as
  /// usual. Returns what stops listening.
  static void Function() onPasteFiles(bool Function(List<(String, Future<Uint8List>)> files) handler) {
    final listener = (web.ClipboardEvent e) {
      final files = e.clipboardData?.files;
      if (files == null || files.length == 0) return;
      final list = [
        for (var i = 0; i < files.length; i++)
          if (files.item(i) case final f?)
            (f.name.isEmpty ? 'pasted.png' : f.name, f.arrayBuffer().toDart.then((b) => b.toDart.asUint8List())),
      ];
      if (handler(list)) {
        e.preventDefault();
        e.stopImmediatePropagation();
      }
    }.toJS;
    final options = web.AddEventListenerOptions(capture: true);
    web.window.addEventListener('paste', listener, options);
    return () => web.window.removeEventListener('paste', listener, web.EventListenerOptions(capture: true));
  }

  /// Prints a web page from a hidden frame; the browser's print dialog can
  /// save it as PDF. The page prints itself (noteHtml's print).
  static Future<void> printHtml(String html, {required String title}) async {
    final frame = web.HTMLIFrameElement()
      ..style.position = 'fixed'
      ..style.width = '0'
      ..style.height = '0'
      ..style.border = '0'
      ..srcdoc = html.toJS;
    web.document.body!.append(frame);
    // Long enough for the dialog; the frame goes when the page does anyway.
    Future.delayed(const Duration(minutes: 5), () => frame.remove());
  }

  /// Shows a file in a new tab when the browser can show it (PDFs,
  /// images, text, audio and video), else downloads it. [path] is only
  /// used natively.
  static Future<bool> openFile({
    required String name,
    required Uint8List data,
    required String mimeType,
    String? path,
  }) async {
    final viewable = !openFileDownloads(mimeType);
    final url = web.URL.createObjectURL(web.Blob([data.toJS].toJS, web.BlobPropertyBag(type: mimeType)));
    // Long enough for the tab to load it or the download to start.
    Future.delayed(const Duration(minutes: 5), () => web.URL.revokeObjectURL(url));
    if (viewable) return web.window.open(url, '_blank') != null;
    final link = web.HTMLAnchorElement()
      ..href = url
      ..download = name;
    web.document.body!.append(link);
    link.click();
    link.remove();
    return true;
  }

  /// Whether [openFile] downloads files of this type, as the browser
  /// cannot show them.
  static bool openFileDownloads(String mimeType) =>
      !RegExp(r'^(image|text|audio|video)/').hasMatch(mimeType) &&
      !mimeType.startsWith('application/pdf') &&
      !mimeType.startsWith('application/json');

  static String openFileLabel(String mimeType) => openFileDownloads(mimeType) ? 'Download' : 'Open in the browser';

  /// Browsers on phones share files; desktop ones mostly do not.
  static bool get canShareFiles {
    final navigator = web.window.navigator as JSObject;
    return navigator.has('share') && navigator.has('canShare');
  }

  /// The browser's share sheet with the file, where it can share files.
  static Future<bool> shareFile({required String name, required Uint8List data, required String mimeType}) async {
    if (!canShareFiles) return false;
    final file = web.File([data.toJS].toJS, name, web.FilePropertyBag(type: mimeType));
    final share = web.ShareData(files: [file].toJS);
    if (!web.window.navigator.canShare(share)) return false;
    try {
      await web.window.navigator.share(share).toDart;
    } catch (e) {
      if (e.toString().contains('AbortError')) return true;
      rethrow;
    }
    return true;
  }

  /// The browser's share sheet, where it has one (phones, Safari).
  static Future<bool> shareText({required String subject, required String text}) async {
    final navigator = web.window.navigator;
    if (!(navigator as JSObject).has('share')) return false;
    try {
      await navigator.share(web.ShareData(title: subject, text: text)).toDart;
    } catch (e) {
      // Closing the sheet is no failure.
      if (e.toString().contains('AbortError')) return true;
      rethrow;
    }
    return true;
  }
}
