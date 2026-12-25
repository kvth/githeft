import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../platform/platform.dart';
import 'note_actions.dart' show showError;
import 'note_preview.dart' show NoteImage;
import 'notebook_files.dart' show openNotebookFile;

/// A sound file of the notebook, like a voice note, to play: a button, a
/// bar to move through it and the time. One plays at a time. Where the app
/// cannot play sound itself (Linux), the button opens it in another app.
class AudioPlayerView extends StatefulWidget {
  const AudioPlayerView({
    super.key,
    required this.notebookId,
    required this.path,
    this.label,
    this.commit = '',
    this.data,
    this.inNotebook = true,
  });

  final String notebookId;

  /// The file in the notebook.
  final String path;

  /// What it is, like the alt text of ![Voice note](voice.m4a).
  final String? label;

  /// The file as it was at this commit; empty for now.
  final String commit;

  /// The file's content when it is loaded already.
  final Uint8List? data;

  /// The file is the one in the notebook now, not an older version or one
  /// in the trash: opening it in another app opens the file itself.
  final bool inNotebook;

  @override
  State<AudioPlayerView> createState() => _AudioPlayerViewState();
}

String formatAudioTime(Duration d) {
  final s = d.inSeconds;
  final h = s ~/ 3600, m = (s ~/ 60) % 60, sec = (s % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$sec' : '$m:$sec';
}

class _AudioPlayerViewState extends State<AudioPlayerView> {
  /// The player that plays now; others show as stopped.
  static _AudioPlayerViewState? _current;

  AudioState _state = stoppedAudio;
  bool _loading = false;
  Timer? _poll;

  /// While the bar is dragged, where to.
  double? _seeking;

  bool get _active => _current == this;
  String get _name => p.posix.basename(widget.path);

  @override
  void dispose() {
    _poll?.cancel();
    if (_active) {
      _current = null;
      unawaited(Device.stopAudio());
    }
    super.dispose();
  }

  Future<Uint8List> _load() async {
    if (widget.data case final data?) return data;
    final file = await NoteImage.fetch(context, widget.notebookId, widget.path, commit: widget.commit);
    return Uint8List.fromList(file.data);
  }

  Future<void> _toggle() async {
    if (!Device.canPlayAudio) {
      setState(() => _loading = true);
      try {
        final data = await _load();
        if (!mounted) return;
        if (widget.inNotebook && widget.commit.isEmpty) {
          await openNotebookFile(context, widget.notebookId, widget.path, data, audioMimeType(_name));
        } else if (!await Device.openFile(name: _name, data: data, mimeType: audioMimeType(_name)) && mounted) {
          showError(context, 'No app here opens $_name');
        }
      } catch (e) {
        if (mounted) showError(context, e);
      } finally {
        if (mounted) setState(() => _loading = false);
      }
      return;
    }
    // Played to the end, it starts again from the beginning.
    if (_active && !_state.finished) {
      if (_state.playing) {
        await Device.pauseAudio();
      } else {
        await Device.resumeAudio();
        _startPolling();
      }
      await _refresh();
      return;
    }
    setState(() => _loading = true);
    try {
      final data = await _load();
      _current?._stopped();
      if (!await Device.playAudio(_name, data)) {
        if (mounted) showError(context, 'This sound file cannot be played here.');
        return;
      }
      _current = this;
      _startPolling();
      await _refresh();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Asks the player where it is while it plays.
  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(milliseconds: 250), (_) => _refresh());
  }

  /// Another one started playing.
  void _stopped() {
    _poll?.cancel();
    if (mounted) setState(() => _state = stoppedAudio);
  }

  Future<void> _refresh() async {
    if (!_active) return;
    final state = await Device.audioState();
    if (!state.playing) _poll?.cancel();
    if (mounted && _active) setState(() => _state = state);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final st = _state;
    final length = st.duration.inMilliseconds;
    final position = _seeking ?? st.position.inMilliseconds.clamp(0, length).toDouble();
    final label = widget.label?.trim();
    final title = label == null || label.isEmpty || label.toLowerCase() == 'audio' ? _name : label;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
          child: Row(
            children: [
              IconButton.filledTonal(
                tooltip: !Device.canPlayAudio
                    ? Device.openFileLabel(audioMimeType(_name))
                    : st.playing
                    ? 'Pause'
                    : 'Play',
                onPressed: _loading ? null : _toggle,
                icon: _loading
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(
                        !Device.canPlayAudio
                            ? Icons.open_in_new
                            : st.playing
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.graphic_eq, size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        if (_active)
                          Text(
                            length > 0
                                ? '${formatAudioTime(Duration(milliseconds: position.round()))} / ${formatAudioTime(st.duration)}'
                                : formatAudioTime(st.position),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                      ],
                    ),
                    if (_active && length > 0)
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          overlayShape: SliderComponentShape.noOverlay,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 4),
                          child: Slider(
                            value: position,
                            max: length.toDouble(),
                            onChanged: (v) => setState(() => _seeking = v),
                            onChangeEnd: (v) async {
                              await Device.seekAudio(Duration(milliseconds: v.round()));
                              await _refresh();
                              if (mounted) setState(() => _seeking = null);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
