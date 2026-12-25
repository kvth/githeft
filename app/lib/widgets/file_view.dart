import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../markdown/code_highlight.dart';
import '../platform/platform.dart' show isAudioName;
import '../state.dart';
import 'audio_player.dart';
import 'bytes_image.dart';
import 'file_drop.dart' show isImageName;
import 'notebook_files.dart' show formatSize, fileIcon, showImage;

/// How a file of the notebook is shown: what is no note, by its name and,
/// once loaded, its content.
enum FileKind { image, pdf, audio, table, text, other }

/// What a file probably is by its name, before it is loaded: for icons.
FileKind fileKindOf(String name) {
  final ext = p.extension(name).toLowerCase();
  if (isImageName(name)) return FileKind.image;
  if (ext == '.pdf') return FileKind.pdf;
  if (isAudioName(name)) return FileKind.audio;
  if (ext == '.csv' || ext == '.tsv') return FileKind.table;
  if (_proseExtensions.contains(ext) || languageOf(name) != null) return FileKind.text;
  return FileKind.other;
}

/// Text files without a language to colour them in.
const _proseExtensions = {'.txt', '.text', '.log', '.org', '.adoc', '.rst', '.nfo', '.srt', '.vtt', '.todo'};

/// Whether [name] is code or data with a language for highlighting.
bool isCodeName(String name) => languageOf(name) != null && !_proseExtensions.contains(p.extension(name).toLowerCase());

/// Files that are text whatever their name, by their start: no NUL bytes,
/// which nearly every binary format has early on.
bool looksLikeText(List<int> data) => !data.take(8000).contains(0);

/// What a loaded file is: its name decides for images, PDFs and tables,
/// its content for the rest.
FileKind fileKindOfData(String name, List<int> data, String mimeType) {
  final kind = fileKindOf(name);
  if (kind == FileKind.image || kind == FileKind.table || kind == FileKind.audio) return kind;
  if (kind == FileKind.pdf || mimeType == 'application/pdf' || _startsWith(data, '%PDF-')) return FileKind.pdf;
  return looksLikeText(data) ? FileKind.text : FileKind.other;
}

bool _startsWith(List<int> data, String prefix) =>
    data.length >= prefix.length && String.fromCharCodes(data.take(prefix.length)) == prefix;

/// A text file's content and how it is stored, so that saving keeps it.
class TextContent {
  const TextContent(this.text, {this.crlf = false, this.bom = false});

  /// Decodes UTF-8 text, or returns null for other encodings, which saving
  /// would garble. Line ends become \n while editing.
  static TextContent? decode(List<int> data) {
    var bytes = data;
    final bom = bytes.length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF;
    if (bom) bytes = bytes.sublist(3);
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      return null;
    }
    // Only files with Windows line ends throughout get them back; mixed
    // ones keep each as it is.
    final crlf = text.contains('\r\n') && '\n'.allMatches(text).length == '\r\n'.allMatches(text).length;
    return TextContent(crlf ? text.replaceAll('\r\n', '\n') : text, crlf: crlf, bom: bom);
  }

  /// The text as editors show it, with \n line ends.
  final String text;

  /// The file has Windows line ends.
  final bool crlf;

  /// The file starts with a UTF-8 byte order mark.
  final bool bom;

  /// [text] as the file stores it.
  String encode(String text) => '${bom ? '\uFEFF' : ''}${crlf ? text.replaceAll('\n', '\r\n') : text}';

  /// The text of the file as stored, as editors show it.
  String decodeText(String stored) {
    final text = bom && stored.startsWith('\uFEFF') ? stored.substring(1) : stored;
    return crlf ? text.replaceAll('\r\n', '\n') : text;
  }
}

/// Languages of files whose names say more than their extensions.
const _languagesByName = {
  'makefile': 'makefile',
  'gnumakefile': 'makefile',
  'dockerfile': 'dockerfile',
  'containerfile': 'dockerfile',
  'cmakelists.txt': 'cmake',
  '.gitignore': 'bash',
  '.gitattributes': 'bash',
  '.editorconfig': 'ini',
  '.env': 'bash',
  '.bashrc': 'bash',
  '.zshrc': 'bash',
  '.profile': 'bash',
};

/// The highlight.js language of a file, from its name or extension.
String? languageOf(String name) {
  final base = p.basename(name).toLowerCase();
  if (_languagesByName[base] case final id?) return languageId(id);
  final ext = p.extension(base);
  if (ext.length < 2) return null;
  final id = languageId(ext.substring(1));
  // plaintext only makes "txt" look like code.
  return id == 'plaintext' ? null : id;
}

/// A file of the notebook read only: images to zoom into, PDFs, tables,
/// text highlighted in its language, or the name and size of anything
/// else.
class FileContentView extends StatelessWidget {
  const FileContentView({super.key, required this.name, required this.data, this.mimeType = ''});

  final String name;
  final List<int> data;
  final String mimeType;

  @override
  Widget build(BuildContext context) {
    final bytes = data is Uint8List ? data as Uint8List : Uint8List.fromList(data);
    switch (fileKindOfData(name, data, mimeType)) {
      case FileKind.image:
        final image = BytesImage(
          data,
          mimeType: mimeType,
          errorBuilder: (_, _, _) => FileInfoView(name: name, size: data.length),
        );
        return GestureDetector(
          onTap: () => showImage(context, title: name, image: image),
          child: Center(child: image),
        );
      case FileKind.pdf:
        return PdfView(data: bytes, name: name);
      case FileKind.audio:
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AudioPlayerView(
                notebookId: AppScope.read(context).current!.id,
                path: name,
                data: bytes,
                inNotebook: false,
              ),
            ),
          ),
        );
      case FileKind.table:
        final text = TextContent.decode(data)?.text ?? utf8.decode(data, allowMalformed: true);
        return CsvTableView(text: text, tabs: p.extension(name).toLowerCase() == '.tsv');
      case FileKind.text:
        return CodeView(text: TextContent.decode(data)?.text ?? latin1.decode(data), language: languageOf(name));
      case FileKind.other:
        return FileInfoView(name: name, size: data.length);
    }
  }
}

/// The icon, name and size of a file the app cannot show.
class FileInfoView extends StatelessWidget {
  const FileInfoView({super.key, required this.name, required this.size, this.children = const []});

  final String name;
  final int size;

  /// Below the size: what to do with it.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(fileIcon(name), size: 64, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(name, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(formatSize(size), style: theme.textTheme.bodyMedium),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Text read only in a monospace font, coloured in [language]. Long files
/// show line by line, uncoloured, to stay quick.
class CodeView extends StatelessWidget {
  const CodeView({super.key, required this.text, this.language});

  final String text;
  final String? language;

  /// Above this, colouring the whole text at once would lag.
  static const maxHighlighted = 200000;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium!.copyWith(
      fontFamily: monoFont,
      fontFamilyFallback: monoFallback,
      fontSize: 13,
      height: 1.4,
    );
    if (text.length > maxHighlighted) {
      final lines = text.split('\n');
      return SelectionArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: lines.length,
          itemBuilder: (context, i) => Text(lines[i], style: style),
        ),
      );
    }
    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [Text.rich(highlightedCode(text, language, style, theme.brightness))],
      ),
    );
  }
}

/// Splits CSV (or with [tabs] TSV) into rows of cells: quoted cells may
/// hold the separator, quotes as "" and line breaks. A CSV file's
/// separator is a comma or, as spreadsheets write it in many countries, a
/// semicolon: whichever the first line has more of.
List<List<String>> parseCsv(String text, {bool tabs = false}) {
  var sep = '\t';
  if (!tabs) {
    final first = text.split('\n').first.replaceAll(RegExp(r'"[^"]*"'), '');
    sep = ';'.allMatches(first).length > ','.allMatches(first).length ? ';' : ',';
  }
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"' && cell.isEmpty) {
      quoted = true;
    } else if (c == sep) {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = [];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}

/// A CSV or TSV file as a table: the first row as its header, rows
/// numbered, scrolling both ways.
class CsvTableView extends StatefulWidget {
  const CsvTableView({super.key, required this.text, this.tabs = false});

  final String text;
  final bool tabs;

  @override
  State<CsvTableView> createState() => _CsvTableViewState();
}

class _CsvTableViewState extends State<CsvTableView> {
  final _horizontal = ScrollController();
  late List<List<String>> _rows;
  late int _columns;
  List<double>? _widths;

  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void didUpdateWidget(CsvTableView old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text || old.tabs != widget.tabs) _parse();
  }

  void _parse() {
    _rows = parseCsv(widget.text, tabs: widget.tabs);
    _columns = _rows.fold(0, (n, r) => math.max(n, r.length));
    _widths = null;
  }

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  /// Each column as wide as its widest cell among the first rows, within
  /// limits.
  List<double> _measure(TextStyle style, TextStyle header, TextScaler scaler) {
    final painter = TextPainter(textDirection: TextDirection.ltr, textScaler: scaler);
    final widths = List.filled(_columns, 48.0);
    for (var r = 0; r < _rows.length && r < 200; r++) {
      for (var c = 0; c < _rows[r].length; c++) {
        painter.text = TextSpan(text: _rows[r][c], style: r == 0 ? header : style);
        painter.layout();
        // The padding, the border and a little room for rounding.
        widths[c] = math.max(widths[c], math.min(painter.width + 28, 320));
      }
    }
    painter.dispose();
    return widths;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_rows.isEmpty) return const Center(child: Text('The table is empty.'));
    final style = theme.textTheme.bodyMedium!;
    final header = style.copyWith(fontWeight: FontWeight.bold);
    final number = theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final widths = _widths ??= _measure(style, header, MediaQuery.textScalerOf(context));
    final numberWidth = math.max(40.0, '${_rows.length}'.length * 9.0 + 16);
    final total = numberWidth + widths.fold(0.0, (a, b) => a + b);
    final border = BorderSide(color: theme.colorScheme.outlineVariant);
    Widget row(int r, {required bool head}) {
      final cells = _rows[r];
      return Container(
        decoration: BoxDecoration(
          color: head
              ? theme.colorScheme.surfaceContainerHigh
              : r.isEven
              ? theme.colorScheme.surfaceContainerLow
              : null,
          border: Border(bottom: border),
        ),
        // Cells of several lines make the whole row taller.
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: numberWidth,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 10, 8, 0),
                  child: Text(head ? '' : '$r', style: number, textAlign: TextAlign.right),
                ),
              ),
              for (var c = 0; c < _columns; c++)
                Container(
                  width: widths[c],
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(border: Border(left: border)),
                  child: Text(
                    c < cells.length ? cells[c] : '',
                    style: head ? header : style,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scrollbar(
      controller: _horizontal,
      child: SingleChildScrollView(
        controller: _horizontal,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: total,
          child: SelectionArea(
            child: Column(
              children: [
                row(0, head: true),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _rows.length - 1,
                    itemBuilder: (context, i) => row(i + 1, head: false),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A PDF, page below page: pinch or Ctrl+scroll to zoom, the page number
/// and a thumb to drag along the side, links that open, text to select
/// and, with [searcher], matches marked.
class PdfView extends StatefulWidget {
  const PdfView({super.key, required this.data, required this.name, this.controller, this.searcher, this.onReady});

  final Uint8List data;
  final String name;
  final PdfViewerController? controller;

  /// Marks its matches; it must belong to [controller].
  final PdfTextSearcher? searcher;

  /// Once the document is shown, when a searcher can be made.
  final VoidCallback? onReady;

  @override
  State<PdfView> createState() => _PdfViewState();
}

class _PdfViewState extends State<PdfView> {
  late final PdfViewerController _controller = widget.controller ?? PdfViewerController();
  int? _page;
  int _pages = 0;

  Future<String?> _askPassword() async {
    if (!mounted) return null;
    final text = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Password'),
        content: TextField(
          controller: text,
          autofocus: true,
          obscureText: true,
          decoration: InputDecoration(labelText: 'Password of ${widget.name}'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, text.text), child: const Text('Open')),
        ],
      ),
    );
    text.dispose();
    return password;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PdfViewer.data(
      widget.data,
      sourceName: widget.name,
      controller: _controller,
      passwordProvider: _askPassword,
      params: PdfViewerParams(
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        margin: 8,
        onViewerReady: (document, controller) {
          setState(() {
            _pages = document.pages.length;
            _page = controller.pageNumber;
          });
          widget.onReady?.call();
        },
        onPageChanged: (page) => setState(() => _page = page),
        pagePaintCallbacks: [if (widget.searcher case final s?) s.pageTextMatchPaintCallback],
        linkHandlerParams: PdfLinkHandlerParams(
          onLinkTap: (link) {
            if (link.url case final url?) {
              launchUrl(url, mode: LaunchMode.externalApplication);
            } else if (link.dest case final dest?) {
              _controller.goToDest(dest);
            }
          },
        ),
        errorBannerBuilder: (context, error, stack, ref) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('${widget.name} cannot be shown: $error', textAlign: TextAlign.center),
          ),
        ),
        viewerOverlayBuilder: (context, size, handleLinkTap) => [
          PdfViewerScrollThumb(
            controller: _controller,
            orientation: ScrollbarOrientation.right,
            thumbSize: const Size(44, 28),
            thumbBuilder: (context, thumbSize, page, controller) => Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 3)],
              ),
              alignment: Alignment.center,
              child: Text(
                page?.toString() ?? '',
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSecondaryContainer),
              ),
            ),
          ),
          if (_pages > 0 && _page != null)
            Positioned(
              left: 12,
              bottom: 12,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.inverseSurface.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Text(
                      '$_page of $_pages',
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onInverseSurface),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The first page of a PDF, small: the thumbnail in lists of files.
class PdfThumbnail extends StatelessWidget {
  const PdfThumbnail({super.key, required this.data, required this.name, required this.placeholder});

  final Uint8List data;
  final String name;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    return PdfDocumentViewBuilder(
      documentRef: PdfDocumentRefData(data, sourceName: 'thumbnail:$name'),
      builder: (context, document) => document == null
          ? placeholder
          : PdfPageView(document: document, pageNumber: 1, maximumDpi: 72, backgroundColor: Colors.white),
      errorBuilder: (context, error, stack) => placeholder,
    );
  }
}
