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
