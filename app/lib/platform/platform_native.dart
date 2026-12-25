import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../backend/backend_native.dart' show dataDirectory;
import 'audio_files.dart';
import 'shared_content.dart';

export 'audio_files.dart';
export 'shared_content.dart';

const _channel = MethodChannel('githeft/platform');

/// Android and Linux.
class Device {
  static bool get isAndroid => Platform.isAndroid;
  static bool get isLinux => Platform.isLinux;
  static bool get isWeb => false;

  /// Folders can be opened by path; on Android after granting the
  /// all-files permission.
  static bool get canOpenFolders => true;

  /// What another app shared when it started Githeft, once.
  static Future<SharedContent?> takeShare() async {
    if (!isAndroid) return null;
    final m = await _channel.invokeMethod<Map<Object?, Object?>>('takeShare');
    return m == null ? null : SharedContent.fromMap(m, readFile);
  }

  /// The web app gets shares through the server instead.
  static String? takeShareId() => null;

  /// Shares that arrive while the app runs.
  static void onShared(void Function(SharedContent) handler) {
    _onShared = handler;
    _listen();
  }

  static void Function(SharedContent)? _onShared;
  static void Function(String notebook, String path)? _onOpenNote;
  static void Function(String kind)? _onNewNote;

  static void _listen() {
    if (!isAndroid) return;
    _channel.setMethodCallHandler((call) async {
      final args = call.arguments as Map<Object?, Object?>;
      switch (call.method) {
        case 'shared':
          _onShared?.call(SharedContent.fromMap(args, readFile));
        case 'openNote':
          _onOpenNote?.call(args['notebook'] as String, args['path'] as String);
        case 'newNote':
          _onNewNote?.call(args['kind'] as String);
      }
    });
  }

  /// Whether notes' reminders ring here: Android's alarms.
  static bool get remindersSupported => isAndroid;

  /// Reads the reminders of all notes and sets their alarms. Asks for the
  /// permission to show notifications when there are any.
  static Future<void> refreshReminders() async {
    if (isAndroid) await _channel.invokeMethod('refreshReminders');
  }

  /// Asks for the permission to show notifications, which reminders need.
  static Future<void> askForNotifications() async {
    if (isAndroid) await _channel.invokeMethod('askForNotifications');
  }

  /// The note of a reminder whose notification started the app, once.
  static Future<(String, String)?> takeOpenNote() async {
    if (!isAndroid) return null;
    final m = await _channel.invokeMapMethod<String, String>('takeOpenNote');
    if (m == null) return null;
    return (m['notebook']!, m['path']!);
  }

  /// Reminders' notifications tapped while the app runs.
  static void onOpenNote(void Function(String notebook, String path) handler) {
    _onOpenNote = handler;
    _listen();
  }

  /// The new note a launcher shortcut, the Quick Settings tile or the home
  /// screen widget started the app for, once: note, checklist, journal or
  /// voice.
  static Future<String?> takeNewNote() async {
    if (!isAndroid) return null;
    return _channel.invokeMethod<String>('takeNewNote');
  }

  /// New notes asked for that way while the app runs.
  static void onNewNote(void Function(String kind) handler) {
    _onNewNote = handler;
    _listen();
  }

  static bool get backgroundSyncSupported => isAndroid || isLinux;

  /// Syncs every [minutes] while the app is closed, or stops that for 0:
  /// WorkManager on Android, a systemd user timer on Linux.
  static Future<void> scheduleBackgroundSync(int minutes) async {
    if (isAndroid) {
      await _channel.invokeMethod('scheduleSync', {'minutes': minutes});
    } else if (isLinux) {
      await _systemdTimer(minutes);
    }
  }

  static Future<void> _systemdTimer(int minutes) async {
    final home = Platform.environment['HOME'];
    if (home == null) throw StateError('HOME is not set');
    final units = Directory('${Platform.environment['XDG_CONFIG_HOME'] ?? '$home/.config'}/systemd/user');
    final service = File('${units.path}/githeft-sync.service');
    final timer = File('${units.path}/githeft-sync.timer');
    Future<void> systemctl(List<String> args) async {
      final r = await Process.run('systemctl', ['--user', ...args]);
      if (r.exitCode != 0) throw StateError('systemctl ${args.join(' ')}: ${r.stderr}');
    }

    if (minutes <= 0) {
      if (await timer.exists()) {
        await systemctl(['disable', '--now', 'githeft-sync.timer']);
        await timer.delete();
        if (await service.exists()) await service.delete();
        await systemctl(['daemon-reload']);
      }
      return;
    }
    final cli = '${File(Platform.resolvedExecutable).parent.path}/githeft-cli';
    if (!await File(cli).exists()) throw StateError('$cli is missing next to the app');
    await units.create(recursive: true);
    await service.writeAsString('''
[Unit]
Description=Sync Githeft notebooks
After=network-online.target

[Service]
Type=oneshot
ExecStart="$cli" -data "$dataDirectory" sync -auto
''');
    await timer.writeAsString('''
[Unit]
Description=Sync Githeft notebooks every $minutes minutes

[Timer]
OnBootSec=5min
OnUnitActiveSec=${minutes}min
Persistent=true

[Install]
WantedBy=timers.target
''');
    await systemctl(['daemon-reload']);
    await systemctl(['enable', '--now', 'githeft-sync.timer']);
  }

  static Future<bool> hasAllFilesAccess() async {
    if (!isAndroid) return true;
    return await _channel.invokeMethod<bool>('hasAllFilesAccess') ?? false;
  }

  /// Opens Android's settings page for the all-files permission.
  static Future<void> requestAllFilesAccess() async {
    if (isAndroid) await _channel.invokeMethod('requestAllFilesAccess');
  }

  /// /storage/emulated/0 on Android.
  static Future<String?> sharedStorageDir() async {
    if (!isAndroid) return null;
    return _channel.invokeMethod<String>('sharedStorageDir');
  }

  /// Turns the folder URI Android's picker returns into a path:
  /// content://…/tree/primary%3ADocuments%2FNotes is
  /// /storage/emulated/0/Documents/Notes.
  static String? treeUriToPath(Uri uri, String storageDir) {
    if (uri.scheme == 'file') return uri.toFilePath();
    final i = uri.pathSegments.indexOf('tree');
    if (i < 0 || i + 1 >= uri.pathSegments.length) return null;
    final id = Uri.decodeComponent(uri.pathSegments[i + 1]);
    final colon = id.indexOf(':');
    if (colon < 0) return null;
    final volume = id.substring(0, colon), rest = id.substring(colon + 1);
    final root = volume == 'primary' ? storageDir : '/storage/$volume';
    return rest.isEmpty ? root : '$root/$rest';
  }

  static Future<Uint8List> readFile(String path) => File(path).readAsBytes();

  /// The files on the clipboard (copied in a file manager), or else the
  /// image on it, which Flutter's Clipboard does not offer: names and
  /// contents.
  static Future<List<(String, Uint8List)>> clipboardFiles() async {
    if (isAndroid) {
      final paths = await _channel.invokeListMethod<String>('clipboardFiles') ?? const [];
      // The copies are named <time>-<index>-<name>.
      return [
        for (final path in paths) (p.basename(path).replaceFirst(RegExp(r'^\d+-\d+-'), ''), await readFile(path)),
      ];
    }
    if (!isLinux) return const [];
    final m = await _channel.invokeMapMethod<String, Object?>('clipboardFiles') ?? const {};
    if (m['png'] case final Uint8List png) return [('pasted.png', png)];
    return [
      for (final path in (m['paths'] as List?)?.cast<String>() ?? const <String>[])
        if (FileSystemEntity.isFileSync(path)) (p.basename(path), await readFile(path)),
    ];
  }

  /// Calls [handler] with files pasted into the page, which handles them
  /// when it returns true; the web only, elsewhere the editor asks
  /// [clipboardFiles] on Ctrl+V. Returns what stops listening.
  static void Function() onPasteFiles(bool Function(List<(String, Future<Uint8List>)> files) handler) => () {};

  /// Shows the system's print dialog for a web page, where it can be saved
  /// as PDF too. On Linux the page opens in the browser, which prints it
  /// when the page asks (noteHtml's print).
  static Future<void> printHtml(String html, {required String title}) async {
    if (isAndroid) {
      await _channel.invokeMethod('printHtml', {'html': html, 'title': title});
      return;
    }
    final name = title.replaceAll(RegExp(r'[^\w -]+'), '').trim();
    final file = File(p.join(Directory.systemTemp.path, 'githeft-${name.isEmpty ? 'note' : name}.html'));
    await file.writeAsString(html);
    if (!await launchUrl(Uri.file(file.path))) throw StateError('No browser to print ${file.path} with');
  }

  /// Opens a file of the notebook in another app. Linux opens the file
  /// itself at [path] (its absolute path, when the notebook is on this
  /// device) in its default app, so edits there land in the notebook;
  /// Android hands a copy of [data] to the app picked for [mimeType].
  /// False when no app takes it.
  static Future<bool> openFile({
    required String name,
    required Uint8List data,
    required String mimeType,
    String? path,
  }) async {
    if (isAndroid) {
      return await _channel.invokeMethod<bool>('openFile', {'name': name, 'data': data, 'mimeType': mimeType}) ?? false;
    }
    if (path == null || !File(path).existsSync()) path = (await _tempCopy(name, data)).path;
    final uri = Uri.file(path);
    // GTK reports success even when no app takes the file.
    if (!await canLaunchUrl(uri)) return false;
    return launchUrl(uri);
  }

  /// Whether [openFile] only downloads files of this type: on the web.
  static bool openFileDownloads(String mimeType) => false;

  /// What [openFile] does for files of this type, as a button says it.
  static String openFileLabel(String mimeType) => 'Open in another app';

  /// Whether [shareFile] can share files here.
  static bool get canShareFiles => isAndroid;

  /// Opens the share sheet with a copy of the file; false where there is
  /// none.
  static Future<bool> shareFile({required String name, required Uint8List data, required String mimeType}) async {
    if (!isAndroid) return false;
    return await _channel.invokeMethod<bool>('shareFile', {'name': name, 'data': data, 'mimeType': mimeType}) ?? false;
  }

  /// A copy of a file in a folder of its own in the temporary directory,
  /// keeping its name for the app that opens it.
  static Future<File> _tempCopy(String name, Uint8List data) async {
    final dir = await Directory.systemTemp.createTemp('githeft-');
    final file = File(p.join(dir.path, name.replaceAll('/', '_')));
    await file.writeAsBytes(data);
    return file;
  }

  /// Opens the share sheet with [text]; false where there is none.
  static Future<bool> shareText({required String subject, required String text}) async {
    if (!isAndroid) return false;
    await _channel.invokeMethod('shareText', {'subject': subject, 'text': text});
    return true;
  }

  /// Whether voice notes can be recorded here: on Android, and on Linux
  /// with PipeWire's, PulseAudio's or ALSA's recorder.
  static bool get canRecordAudio => isAndroid || _linuxRecorder != null;

  /// The command that records on Linux, the first one installed.
  static final String? _linuxRecorder = !Platform.isLinux
      ? null
      : const ['pw-record', 'parecord', 'arecord'].where((c) {
          final path = Platform.environment['PATH'] ?? '/usr/bin:/bin';
          return path.split(':').any((dir) => dir.isNotEmpty && File(p.join(dir, c)).existsSync());
        }).firstOrNull;

  static Process? _recorder;
  static File? _recording;

  /// Starts recording from the microphone, asking for it on Android first;
  /// false when it may not or cannot be used.
  static Future<bool> startRecording() async {
    if (isAndroid) return await _channel.invokeMethod<bool>('recordStart') ?? false;
    final command = _linuxRecorder;
    if (command == null) return false;
    await cancelRecording();
    final dir = await Directory.systemTemp.createTemp('githeft-voice-');
    final file = File(p.join(dir.path, 'voice.wav'));
    // Speech needs no more than 16 kHz mono.
    final args = switch (command) {
      'pw-record' => ['--rate', '16000', '--channels', '1', file.path],
      'parecord' => ['--rate=16000', '--channels=1', '--file-format=wav', file.path],
      _ => ['-q', '-f', 'S16_LE', '-r', '16000', '-c', '1', '-t', 'wav', file.path],
    };
    try {
      final process = await Process.start(command, args);
      // Recorders that fail say so at once.
      final failed = await process.exitCode.timeout(const Duration(milliseconds: 300), onTimeout: () => -1);
      if (failed != -1) return false;
      _recorder = process;
      _recording = file;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// How loud it is while recording, from 0 to 1; null where that is not
  /// known.
  static Future<double?> recordingLevel() async {
    if (isAndroid) return await _channel.invokeMethod<double>('recordLevel');
    return null;
  }

  /// Stops recording: the recorded file's name and content, or null when
  /// nothing was recorded.
  static Future<(String, Uint8List)?> stopRecording() async {
    if (isAndroid) {
      final path = await _channel.invokeMethod<String>('recordStop');
      if (path == null) return null;
      final file = File(path);
      final data = await file.readAsBytes();
      await file.delete();
      return ('voice.m4a', data);
    }
    final process = _recorder, file = _recording;
    _recorder = _recording = null;
    if (process == null || file == null) return null;
    process.kill(ProcessSignal.sigint);
    await process.exitCode.timeout(
      const Duration(seconds: 3),
      onTimeout: () {
        process.kill();
        return -1;
      },
    );
    if (!file.existsSync()) return null;
    final data = await file.readAsBytes();
    await file.parent.delete(recursive: true);
    // A WAV header and nothing after it.
    return data.length <= 44 ? null : ('voice.wav', data);
  }

  static Future<void> cancelRecording() async {
    if (isAndroid) {
      await _channel.invokeMethod('recordCancel');
      return;
    }
    final process = _recorder, file = _recording;
    _recorder = _recording = null;
    process?.kill();
    if (file != null && file.parent.existsSync()) await file.parent.delete(recursive: true);
  }

  /// Whether audio plays in the app; elsewhere it opens in another app.
  static bool get canPlayAudio => isAndroid;

  /// Plays a sound file from the start, stopping what played before; false
  /// when it cannot be played.
  static Future<bool> playAudio(String name, Uint8List data) async {
    if (!isAndroid) return false;
    final dir = Directory(p.join((await getTemporaryDirectory()).path, 'audio'));
    if (dir.existsSync()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, p.basename(name)));
    await file.writeAsBytes(data);
    return await _channel.invokeMethod<bool>('audioPlay', {'path': file.path}) ?? false;
  }

  static Future<void> pauseAudio() async {
    if (isAndroid) await _channel.invokeMethod('audioPause');
  }

  static Future<void> resumeAudio() async {
    if (isAndroid) await _channel.invokeMethod('audioResume');
  }

  static Future<void> seekAudio(Duration to) async {
    if (isAndroid) await _channel.invokeMethod('audioSeek', {'ms': to.inMilliseconds});
  }

  static Future<void> stopAudio() async {
    if (isAndroid) await _channel.invokeMethod('audioStop');
  }

  static Future<AudioState> audioState() async {
    if (!isAndroid) return stoppedAudio;
    final m = await _channel.invokeMapMethod<String, Object>('audioState');
    if (m == null) return stoppedAudio;
    return (
      position: Duration(milliseconds: m['position'] as int),
      duration: Duration(milliseconds: m['duration'] as int),
      playing: m['playing'] as bool,
      finished: m['finished'] as bool,
    );
  }
}
