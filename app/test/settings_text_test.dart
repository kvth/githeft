import 'package:flutter_test/flutter_test.dart';
import 'package:githeft/widgets/settings_text.dart';

/// The setting at the | in [text].
SettingLine? at(String text) => settingAt(text.replaceFirst('|', ''), text.indexOf('|'));

void main() {
  test('the setting at the cursor', () {
    expect(at('version: 2\nnewNote|Name: datetime\n')!.key, 'newNoteName');
    final nested = at('editor:\n  formatOnSave: true\n\n  list|Marker: "-" # mine\n')!;
    expect(nested.key, 'editor.listMarker');
    expect(nested.value, '"-" # mine');
    expect(nested.commented, false);
    expect(at('tags:\n  colors:\n    wo|rk: blue\n')!.key, 'tags.colors.work');
    final commented = at('# Help text: here\n# editor:\n#   format|OnSave: true\n')!;
    expect(commented.key, 'editor.formatOnSave');
    expect(commented.commented, true);
    expect(at('# Remove the # before| a setting\n'), isNull);
    expect(at('editor:\n  - a|\n'), isNull);
  });

  test('setting a value', () {
    const text = 'editor:\n  listMarker: "*" # old\n';
    final line = settingAt(text, text.indexOf('list'))!;
    final (set, end) = setSetting(text, line, "'-'");
    expect(set, "editor:\n  listMarker: '-'\n");
    expect(set.substring(0, end).endsWith("'-'"), true);
  });

  test('using a recommended setting', () {
    const text = '# On saving:\n# editor:\n#   formatOnSave: true\n#   listMarker: \'-\'\n';
    final line = settingAt(text, text.indexOf('format'))!;
    expect(uncommentSetting(text, line), "# On saving:\neditor:\n  formatOnSave: true\n#   listMarker: '-'\n");
  });

  test('adding settings in their sections', () {
    var (text, end) = addSetting('version: 2\n', 'editor.formatOnSave', 'true');
    expect(text, 'version: 2\neditor:\n  formatOnSave: true\n');
    expect(text.substring(0, end), 'version: 2\neditor:\n  formatOnSave: true');
    (text, end) = addSetting(text, 'editor.listMarker', "'-'");
    expect(text, "version: 2\neditor:\n  formatOnSave: true\n  listMarker: '-'\n");
    (text, end) = addSetting(text, 'titleFrom', 'filename');
    expect(text, "version: 2\neditor:\n  formatOnSave: true\n  listMarker: '-'\ntitleFrom: filename\n");
    // There already: the cursor goes to it.
    final (same, at) = addSetting(text, 'editor.formatOnSave', 'false');
    expect(same, text);
    expect(same.substring(0, at).endsWith('formatOnSave: true'), true);
    // Commented-out sections do not count; four spaces of indent stay.
    expect(
      addSetting('# editor:\n#   x: 1\nfrontMatter:\n    tagsKey: k\n# end\n', 'frontMatter.dateFormat', 'date').$1,
      '# editor:\n#   x: 1\nfrontMatter:\n    tagsKey: k\n    dateFormat: date\n# end\n',
    );
    expect(addSetting('', 'newNoteName', 'datetime').$1, 'newNoteName: datetime\n');
  });
}
