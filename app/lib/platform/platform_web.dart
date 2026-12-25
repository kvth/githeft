import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'audio_files.dart';
import 'shared_content.dart';

export 'audio_files.dart';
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

  /// The new note the installed web app's shortcuts open it for, with
  /// ?new=note (checklist, journal, voice); taken off the address, like
  /// shares.
  static Future<String?> takeNewNote() async {
    final kind = Uri.base.queryParameters['new'];
    if (kind == null || kind.isEmpty) return null;
    final rest = Map.of(Uri.base.queryParameters)..remove('new');
    final clean = rest.isEmpty ? Uri.base.replace(query: '') : Uri.base.replace(queryParameters: rest);
    web.window.history.replaceState(null, '', clean.toString().replaceFirst(RegExp(r'\?(?=#|$)'), ''));
    return kind;
  }

  static void onNewNote(void Function(String kind) handler) {}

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

  /// Browsers record from the microphone on secure pages (https or
  /// localhost).
  static bool get canRecordAudio =>
      web.window.isSecureContext && (web.window.navigator as JSObject).has('mediaDevices');

  static web.MediaStream? _stream;
  static web.MediaRecorder? _recorder;
  static List<web.Blob> _chunks = [];
  static web.AudioContext? _audioContext;
  static web.AnalyserNode? _analyser;

  /// Starts recording from the microphone, which the browser asks for;
  /// false when it may not or cannot be used.
  static Future<bool> startRecording() async {
    await cancelRecording();
    try {
      final stream = await web.window.navigator.mediaDevices
          .getUserMedia(web.MediaStreamConstraints(audio: true.toJS))
          .toDart;
      _stream = stream;
      final recorder = web.MediaRecorder(stream);
      _chunks = [];
      recorder.ondataavailable = (web.BlobEvent e) {
        if (e.data.size > 0) _chunks.add(e.data);
      }.toJS;
      recorder.start(1000);
      _recorder = recorder;
      final context = web.AudioContext();
      final analyser = context.createAnalyser()..fftSize = 1024;
      context.createMediaStreamSource(stream).connect(analyser);
      _audioContext = context;
      _analyser = analyser;
      return true;
    } catch (_) {
      _release();
      return false;
    }
  }

  /// How loud it is while recording, from 0 to 1.
  static Future<double?> recordingLevel() async {
    final analyser = _analyser;
    if (analyser == null) return null;
    final samples = JSUint8Array.withLength(analyser.fftSize);
    analyser.getByteTimeDomainData(samples);
    var peak = 0;
    for (final v in samples.toDart) {
      peak = math.max(peak, (v - 128).abs());
    }
    return peak / 128;
  }

  /// Stops recording: the recorded file's name and content, or null when
  /// nothing was recorded.
  static Future<(String, Uint8List)?> stopRecording() async {
    final recorder = _recorder;
    if (recorder == null) return null;
    final stopped = Completer<void>();
    recorder.onstop = (web.Event _) {
      stopped.complete();
    }.toJS;
    recorder.stop();
    await stopped.future;
    final type = recorder.mimeType;
    final chunks = _chunks;
    _release();
    if (chunks.isEmpty) return null;
    final blob = web.Blob(chunks.toJS, web.BlobPropertyBag(type: type));
    final data = (await blob.arrayBuffer().toDart).toDart.asUint8List();
    final ext = type.contains('ogg')
        ? 'ogg'
        : type.contains('mp4')
        ? 'm4a'
        : 'webm';
    return data.isEmpty ? null : ('voice.$ext', data);
  }

  static Future<void> cancelRecording() async {
    final recorder = _recorder;
    if (recorder != null && recorder.state != 'inactive') recorder.stop();
    _release();
  }

  static void _release() {
    final tracks = _stream?.getTracks().toDart ?? const [];
    for (final t in tracks) {
      t.stop();
    }
    _audioContext?.close();
    _stream = null;
    _recorder = null;
    _chunks = [];
    _audioContext = null;
    _analyser = null;
  }

  static bool get canPlayAudio => true;

  static web.HTMLAudioElement? _audio;
  static String? _audioUrl;

  /// Plays a sound file from the start, stopping what played before; false
  /// when the browser cannot play it.
  static Future<bool> playAudio(String name, Uint8List data) async {
    await stopAudio();
    final url = web.URL.createObjectURL(web.Blob([data.toJS].toJS, web.BlobPropertyBag(type: audioMimeType(name))));
    final audio = web.HTMLAudioElement()..src = url;
    _audio = audio;
    _audioUrl = url;
    try {
      await audio.play().toDart;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> pauseAudio() async => _audio?.pause();

  static Future<void> resumeAudio() async {
    await _audio?.play().toDart;
  }

  static Future<void> seekAudio(Duration to) async {
    _audio?.currentTime = to.inMilliseconds / 1000;
  }

  static Future<void> stopAudio() async {
    _audio?.pause();
    if (_audioUrl case final url?) web.URL.revokeObjectURL(url);
    _audio = null;
    _audioUrl = null;
  }

  static Future<AudioState> audioState() async {
    final audio = _audio;
    if (audio == null) return stoppedAudio;
    Duration seconds(num s) => Duration(milliseconds: (s * 1000).round());
    // Recordings of some browsers have no length until played through.
    final length = audio.duration;
    return (
      position: seconds(audio.currentTime),
      duration: length.isFinite ? seconds(length) : Duration.zero,
      playing: !audio.paused,
      finished: audio.ended,
    );
  }
}
