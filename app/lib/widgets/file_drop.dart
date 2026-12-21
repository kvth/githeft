import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';

/// A file to store in the notebook: its name and its content.
typedef NewFile = (String, Future<Uint8List>);

/// Whether a file name looks like an image, as the core's notes.IsImage
/// says. HEIC and AVIF only show where the platform decodes them (Android,
/// browsers for AVIF); elsewhere their error builders take over.
bool isImageName(String name) =>
    RegExp(r'\.(png|jpe?g|gif|webp|bmp|svg|heic|heif|avif)$', caseSensitive: false).hasMatch(name);

/// Takes files dragged onto [child] from the file manager or, on the web,
/// from the computer, while its page is the one on top. Shows [label]
/// while files hover over it.
class FileDropTarget extends StatefulWidget {
  const FileDropTarget({
    super.key,
    required this.label,
    required this.onDrop,
    required this.child,
    this.enabled = true,
  });

  final String label;
  final ValueChanged<List<NewFile>> onDrop;
  final Widget child;
  final bool enabled;

  @override
  State<FileDropTarget> createState() => _FileDropTargetState();
}

class _FileDropTargetState extends State<FileDropTarget> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    // Pages below the top one keep listening otherwise and would take the
    // same drop.
    final onTop = ModalRoute.of(context)?.isCurrent ?? true;
    final theme = Theme.of(context);
    return DropTarget(
      enable: widget.enabled && onTop,
      onDragEntered: (_) => setState(() => _hovering = true),
      onDragExited: (_) => setState(() => _hovering = false),
      onDragDone: (details) {
        setState(() => _hovering = false);
        final files = [
          for (final f in details.files)
            if (f is! DropItemDirectory) (f.name, f.readAsBytes()),
        ];
        if (files.isNotEmpty) widget.onDrop(files);
      },
      child: Stack(
        children: [
          widget.child,
          if (_hovering)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
                    border: Border.all(color: theme.colorScheme.primary, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.file_download_outlined, color: theme.colorScheme.onPrimaryContainer),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.label,
                          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
