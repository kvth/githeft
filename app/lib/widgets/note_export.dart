import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/html_export.dart';
import '../markdown/syntax.dart';
import '../platform/platform.dart';
import '../state.dart';
import 'note_actions.dart';

/// Asks how to export a note and does it: as a web page with its images
/// inside, printed (or saved as PDF from the print dialog), or as its
/// Markdown file. [text] may start with the front matter; otherwise
/// [frontMatter] is the note's.
Future<void> exportNote(
  BuildContext context, {
  required String notebookId,
  required String folder,
  required String title,
  required String text,
  String? frontMatter,
}) async {
  final how = await showModalBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.print_outlined),
            title: const Text('Print or save as PDF'),
            onTap: () => Navigator.pop(context, 'print'),
          ),
          ListTile(
            leading: const Icon(Icons.html),
            title: const Text('Web page (HTML)'),
            subtitle: const Text('One file, images included'),
            onTap: () => Navigator.pop(context, 'html'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Markdown file'),
            onTap: () => Navigator.pop(context, 'md'),
          ),
        ],
      ),
    ),
  );
  if (how == null || !context.mounted) return;
  final state = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  final (own, body) = splitFrontMatter(text);
  final front = own ?? frontMatter;
  final name = title.replaceAll(RegExp(r'[/\\:*?"<>|\x00-\x1f]'), '_').trim();
  final file = name.isEmpty ? 'note' : name;

  Future<(List<int>, String)?> load(String src) async {
    final rel = p.posix.normalize(p.posix.join(folder, src));
    if (rel.startsWith('..')) return null;
    final res = await state.api.getFile(GetFileRequest(notebookId: notebookId, path: rel));
    return (res.data, res.mimeType);
  }

  try {
    switch (how) {
      case 'print':
        final html = await noteHtml(
          title: title,
          body: body,
          frontMatter: front,
          loadImage: load,
          // Android prints the page itself.
          print: !Device.isAndroid,
        );
        await Device.printHtml(html, title: title);
      case 'html':
        final html = await noteHtml(title: title, body: body, frontMatter: front, loadImage: load);
        final saved = await FilePicker.saveFile(
          dialogTitle: 'Export note',
          fileName: '$file.html',
          bytes: Uint8List.fromList(utf8.encode(html)),
          mimeType: 'text/html',
        );
        if (saved != null) messenger.showSnackBar(const SnackBar(content: Text('Note exported')));
      case 'md':
        final markdown = front == null ? body : '---\n$front\n---\n$body';
        final saved = await FilePicker.saveFile(
          dialogTitle: 'Export note',
          fileName: '$file.md',
          bytes: Uint8List.fromList(utf8.encode(markdown)),
          mimeType: 'text/markdown',
        );
        if (saved != null) messenger.showSnackBar(const SnackBar(content: Text('Note exported')));
    }
  } catch (e) {
    if (context.mounted) showError(context, 'Export failed: ${errorText(e)}');
  }
}
