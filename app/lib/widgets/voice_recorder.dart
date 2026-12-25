import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../platform/platform.dart';
import 'audio_player.dart' show formatAudioTime;
import 'note_actions.dart' show showError;

/// A recorded voice note: the file's name and content, and how long it is.
typedef VoiceNote = ({String name, Uint8List data, Duration length});

/// Records from the microphone in a sheet that shows the time and how loud
/// it is, until Done; null when cancelled or nothing could be recorded.
Future<VoiceNote?> recordVoice(BuildContext context) => showModalBottomSheet<VoiceNote>(
  context: context,
  isDismissible: false,
  enableDrag: false,
  builder: (_) => const _Recorder(),
);

class _Recorder extends StatefulWidget {
  const _Recorder();

  @override
  State<_Recorder> createState() => _RecorderState();
}

class _RecorderState extends State<_Recorder> {
  final _clock = Stopwatch();
  Timer? _tick;
  bool _started = false, _stopping = false;

  /// How loud it is, from 0 to 1; null where that is not known.
  double? _level;

  /// Recent levels, newest last, for the bars.
  final List<double> _levels = [];

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _tick?.cancel();
    if (_started && !_stopping) unawaited(Device.cancelRecording());
    super.dispose();
  }

  Future<void> _start() async {
    final ok = await Device.startRecording();
    if (!mounted) {
      if (ok) await Device.cancelRecording();
      return;
    }
    if (!ok) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('The microphone cannot be used. Allow Githeft to use it in the settings.')),
      );
      return;
    }
    _clock.start();
    setState(() => _started = true);
    _tick = Timer.periodic(const Duration(milliseconds: 100), (_) async {
      final level = await Device.recordingLevel();
      if (!mounted) return;
      setState(() {
        _level = level;
        if (level != null) {
          _levels.add(level);
          if (_levels.length > 40) _levels.removeAt(0);
        }
      });
    });
  }

  Future<void> _done() async {
    setState(() => _stopping = true);
    _tick?.cancel();
    _clock.stop();
    try {
      final rec = await Device.stopRecording();
      if (!mounted) return;
      if (rec == null) {
        Navigator.pop(context);
        showError(context, 'Nothing was recorded.');
        return;
      }
      Navigator.pop<VoiceNote>(context, (name: rec.$1, data: rec.$2, length: _clock.elapsed));
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        showError(context, e);
      }
    }
  }

  Future<void> _cancel() async {
    _stopping = true;
    _tick?.cancel();
    await Device.cancelRecording();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_started ? 'Recording' : 'Starting…', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                formatAudioTime(_clock.elapsed),
                style: theme.textTheme.displaySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: _level == null
                    ? Center(child: Icon(Icons.mic, size: 40, color: _started ? colors.error : colors.onSurfaceVariant))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final l in [...List.filled(40 - _levels.length, 0.0), ..._levels])
                            Container(
                              width: 4,
                              height: 4 + 44 * l.clamp(0.0, 1.0),
                              margin: const EdgeInsets.symmetric(horizontal: 1.5),
                              decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(2)),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: _stopping ? null : _cancel,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Discard'),
                  ),
                  FilledButton.icon(
                    onPressed: _started && !_stopping ? _done : null,
                    icon: const Icon(Icons.stop),
                    label: const Text('Done'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
