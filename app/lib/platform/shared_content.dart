import 'dart:typed_data';

/// Text and files another app shared into Githeft.
class SharedContent {
  SharedContent({this.text = '', this.subject = '', this.files = const []});

  /// From Android, where the files are copies in the app's cache.
  factory SharedContent.fromMap(Map<Object?, Object?> m, Future<Uint8List> Function(String path) read) =>
      SharedContent(
        text: (m['text'] as String?) ?? '',
        subject: (m['subject'] as String?) ?? '',
        files: [
          for (final f in (m['files'] as List<Object?>?) ?? const [])
            // The copies are named <time>-<index>-<name>.
            (
              (f as String).split('/').last.replaceFirst(RegExp(r'^\d+-\d+-'), ''),
              read(f),
            ),
        ],
      );

  final String text;
  final String subject;

  /// Names and contents of the shared files.
  final List<(String, Future<Uint8List>)> files;

  bool get isEmpty => text.trim().isEmpty && subject.trim().isEmpty && files.isEmpty;
}
