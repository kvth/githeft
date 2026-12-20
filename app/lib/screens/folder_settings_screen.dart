import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import 'settings_file_screen.dart';

/// The settings a folder's .githeft.yaml sets for the notes in it and its
/// subfolders: how new notes are named and get their front matter, and how
/// the editor writes them. Each one is inherited from the folders above
/// (and .editorconfig) unless set here. For the root ([folder] empty) only
/// the editor settings: the others are in the notebook's settings.
class FolderSettingsScreen extends StatefulWidget {
  const FolderSettingsScreen({super.key, required this.folder, this.notebookId});

  final String folder;

  /// The notebook; null for the open one.
  final String? notebookId;

  @override
  State<FolderSettingsScreen> createState() => _FolderSettingsScreenState();
}

class _FolderSettingsScreenState extends State<FolderSettingsScreen> {
  FolderSettings? _own;
  late FolderSettings _inherited;
  late Map<String, String> _from;
  final _createdKey = TextEditingController();
  final _modifiedKey = TextEditingController();
  final _tagsKey = TextEditingController();
  final _extra = TextEditingController();
  String? _error;
  bool _busy = false;

  bool get _root => widget.folder.isEmpty;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_own == null && _error == null) _load();
  }

  @override
  void dispose() {
    for (final c in [_createdKey, _modifiedKey, _tagsKey, _extra]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      _show(
        await state.api.getFolderSettings(
          GetFolderSettingsRequest(notebookId: widget.notebookId ?? state.current!.id, folder: widget.folder),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  void _show(GetFolderSettingsResponse res) {
    if (!mounted) return;
    setState(() {
      _own = res.own.deepCopy();
      _inherited = res.inherited;
      _from = res.inheritedFrom;
      _createdKey.text = res.own.createdKey;
      _modifiedKey.text = res.own.modifiedKey;
      _tagsKey.text = res.own.tagsKey;
      _extra.text = res.own.extraFrontMatter;
    });
  }

  Future<void> _save() async {
    final state = AppScope.read(context);
    final own = _own!.deepCopy();
    for (final (c, set, clear) in [
      (_createdKey, (String v) => own.createdKey = v, own.clearCreatedKey),
      (_modifiedKey, (String v) => own.modifiedKey = v, own.clearModifiedKey),
      (_tagsKey, (String v) => own.tagsKey = v, own.clearTagsKey),
      (_extra, (String v) => own.extraFrontMatter = v, own.clearExtraFrontMatter),
    ]) {
      final v = c.text.trim();
      v.isEmpty ? clear() : set(v);
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await state.api.setFolderSettings(
        SetFolderSettingsRequest(
          notebookId: widget.notebookId ?? state.current!.id,
          folder: widget.folder,
          settings: own,
        ),
      );
      state.changedIn(widget.notebookId ?? state.current!.id);
      if (!mounted) return;
      _show(res);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved in ${_file()}')));
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Opens the .githeft.yaml itself; what was changed there shows after.
  Future<void> _editText() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsFileScreen(folder: widget.folder, notebookId: widget.notebookId),
      ),
    );
    if (mounted) await _load();
  }

  String _file() => _root ? '.githeft.yaml' : '${widget.folder}/.githeft.yaml';

  /// Where an inherited setting comes from, by its key in .githeft.yaml.
  String _source(String key, {required String fallback}) {
    final f = _from[key];
    if (f == null) return fallback;
    if (f == '.githeft.yaml') return 'notebook';
    if (f.endsWith('.editorconfig')) return f;
    return f.replaceFirst(RegExp(r'\.githeft\.yaml$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final own = _own;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(title, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
    );
    const gap = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(
        title: Text(_root ? 'Editing' : 'Folder settings'),
        actions: [
          IconButton(tooltip: 'Edit as text', icon: const Icon(Icons.code), onPressed: _busy ? null : _editText),
          if (own != null) TextButton(onPressed: _busy ? null : _save, child: const Text('Save')),
        ],
      ),
      body: own == null
          ? Center(
              child: _error != null
                  ? Padding(padding: const EdgeInsets.all(16), child: Text(_error!))
                  : const CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  _root
                      ? 'How notes are written in the whole notebook, kept in its .githeft.yaml so every device '
                            'uses them. Folders can change them in their own settings, and a note under githeft: '
                            'in its front matter. Settings of .editorconfig files count too.'
                      : 'For the notes in ${widget.folder} and its subfolders, kept in ${_file()} so every '
                            'device uses them. Settings left to inherit come from the folders above, the '
                            "notebook's settings or .editorconfig.",
                  style: theme.textTheme.bodyMedium,
                ),
                if (!_root) ..._noteSettings(own, section, gap),
                section('Editing'),
                ..._editorSettings(own.ensureEditor(), _inherited.editor, gap),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
                ),
              ],
            ),
    );
  }

  List<Widget> _noteSettings(FolderSettings own, Widget Function(String) section, Widget gap) {
    final inh = _inherited;
    String from(String key) => _source(key, fallback: 'notebook');
    const names = {'title': 'From the title', 'datetime': 'Date and time'};
    const titles = {'heading': 'First heading', 'frontmatter': 'Front matter', 'filename': 'File name'};
    const dates = {
      'iso8601': '2026-08-26T19:27:20',
      'iso8601zone': '2026-08-26T19:27:20+02:00',
      'date': '2026-08-26',
      'unix': 'Unix time (seconds)',
      'unixms': 'Unix time (milliseconds)',
      'none': 'No dates',
    };
    String nameKey(NewNoteName n) => n == NewNoteName.NEW_NOTE_NAME_DATE_TIME ? 'datetime' : 'title';
    String titleKey(TitleFrom t) => switch (t) {
      TitleFrom.TITLE_FROM_FRONT_MATTER => 'frontmatter',
      TitleFrom.TITLE_FROM_FILE_NAME => 'filename',
      _ => 'heading',
    };
    const dateEnums = {
      'iso8601': DateFormat.DATE_FORMAT_ISO8601,
      'iso8601zone': DateFormat.DATE_FORMAT_ISO8601_ZONE,
      'date': DateFormat.DATE_FORMAT_DATE,
      'unix': DateFormat.DATE_FORMAT_UNIX,
      'unixms': DateFormat.DATE_FORMAT_UNIX_MS,
      'none': DateFormat.DATE_FORMAT_NONE,
    };
    String dateKey(DateFormat d) =>
        dateEnums.entries.firstWhere((e) => e.value == d, orElse: () => dateEnums.entries.first).key;
    InputDecoration text(String label, String inherited, String key) => InputDecoration(
      labelText: label,
      hintText: inherited,
      helperText: 'Empty: ${inherited.isEmpty ? 'none' : inherited} (${from(key)})',
      border: const OutlineInputBorder(),
    );
    return [
      section('New notes'),
      _Choice(
        label: 'File names',
        value: own.hasNewNoteName() ? nameKey(own.newNoteName) : '',
        choices: names,
        inherited: '${names[nameKey(inh.newNoteName)]} (${from('newNoteName')})',
        onChanged: (v) => setState(
          () => v.isEmpty
              ? own.clearNewNoteName()
              : own.newNoteName = v == 'datetime'
                    ? NewNoteName.NEW_NOTE_NAME_DATE_TIME
                    : NewNoteName.NEW_NOTE_NAME_TITLE,
        ),
      ),
      gap,
      _Choice(
        label: 'Titles come from',
        value: own.hasTitleFrom() ? titleKey(own.titleFrom) : '',
        choices: titles,
        inherited: '${titles[titleKey(inh.titleFrom)]} (${from('titleFrom')})',
        onChanged: (v) => setState(
          () => v.isEmpty
              ? own.clearTitleFrom()
              : own.titleFrom = switch (v) {
                  'frontmatter' => TitleFrom.TITLE_FROM_FRONT_MATTER,
                  'filename' => TitleFrom.TITLE_FROM_FILE_NAME,
                  _ => TitleFrom.TITLE_FROM_HEADING,
                },
        ),
      ),
      gap,
      _Choice(
        label: 'Front matter in new notes',
        value: own.hasFrontMatterDisabled() ? (own.frontMatterDisabled ? 'off' : 'on') : '',
        choices: const {'on': 'Yes', 'off': 'Only for tags and types'},
        inherited: '${inh.frontMatterDisabled ? 'Only for tags and types' : 'Yes'} (${from('frontMatter.disabled')})',
        onChanged: (v) =>
            setState(() => v.isEmpty ? own.clearFrontMatterDisabled() : own.frontMatterDisabled = v == 'off'),
      ),
      gap,
      _Choice(
        label: 'Dates',
        value: own.hasDateFormat() ? dateKey(own.dateFormat) : '',
        choices: dates,
        inherited: '${dates[dateKey(inh.dateFormat)]} (${from('frontMatter.dateFormat')})',
        onChanged: (v) => setState(() => v.isEmpty ? own.clearDateFormat() : own.dateFormat = dateEnums[v]!),
      ),
      gap,
      TextField(controller: _createdKey, decoration: text('Created key', inh.createdKey, 'frontMatter.createdKey')),
      gap,
      TextField(controller: _modifiedKey, decoration: text('Modified key', inh.modifiedKey, 'frontMatter.modifiedKey')),
      gap,
      TextField(controller: _tagsKey, decoration: text('Tags key', inh.tagsKey, 'frontMatter.tagsKey')),
      gap,
      TextField(
        controller: _extra,
        minLines: 2,
        maxLines: 6,
        decoration: text('Extra front matter', inh.extraFrontMatter, 'frontMatter.extra'),
      ),
    ];
  }

  List<Widget> _editorSettings(EditorSettings own, EditorSettings inh, Widget gap) {
    String from(String key) => _source(key, fallback: 'default');
    String onOff(bool v) => v ? 'Yes' : 'No';
    const yesNo = {'on': 'Yes', 'off': 'No'};
    String boolKey(bool has, bool v) => has ? (v ? 'on' : 'off') : '';
    const markers = {'-': '- (dash)', '*': '* (asterisk)', '+': '+ (plus)'};
    final sizes = {
      for (final n in {2, 4, 8, if (own.hasIndentSize()) own.indentSize}) '$n': '$n',
    };
    return [
      _Choice(
        label: 'Line up tables while typing',
        value: boolKey(own.hasAlignTables(), own.alignTables),
        choices: yesNo,
        inherited: '${onOff(inh.alignTables)} (${from('editor.alignTables')})',
        onChanged: (v) => setState(() => v.isEmpty ? own.clearAlignTables() : own.alignTables = v == 'on'),
      ),
      gap,
      _Choice(
        label: 'Format on saving',
        helper: 'Lines up every table and writes all bullets alike',
        value: boolKey(own.hasFormatOnSave(), own.formatOnSave),
        choices: yesNo,
        inherited: '${onOff(inh.formatOnSave)} (${from('editor.formatOnSave')})',
        onChanged: (v) => setState(() => v.isEmpty ? own.clearFormatOnSave() : own.formatOnSave = v == 'on'),
      ),
      gap,
      _Choice(
        label: 'Bullets',
        helper: 'Of new lists, and of all lists when formatting on saving',
        value: own.hasListMarker() ? own.listMarker : '',
        choices: markers,
        inherited: inh.hasListMarker()
            ? '${markers[inh.listMarker] ?? inh.listMarker} (${from('editor.listMarker')})'
            : '- for new lists, others kept',
        onChanged: (v) => setState(() => v.isEmpty ? own.clearListMarker() : own.listMarker = v),
      ),
      gap,
      _Choice(
        label: 'Remove spaces at line ends on saving',
        helper: 'Two spaces that break a line stay',
        value: boolKey(own.hasTrimTrailingWhitespace(), own.trimTrailingWhitespace),
        choices: yesNo,
        inherited: '${onOff(inh.trimTrailingWhitespace)} (${from('editor.trimTrailingWhitespace')})',
        onChanged: (v) =>
            setState(() => v.isEmpty ? own.clearTrimTrailingWhitespace() : own.trimTrailingWhitespace = v == 'on'),
      ),
      gap,
      _Choice(
        label: 'Line break at the end',
        value: boolKey(own.hasFinalNewline(), own.finalNewline),
        choices: const {'on': 'Add on saving', 'off': 'Remove on saving'},
        inherited: inh.hasFinalNewline()
            ? '${inh.finalNewline ? 'Add' : 'Remove'} on saving (${from('editor.finalNewline')})'
            : 'Leave as it is',
        onChanged: (v) => setState(() => v.isEmpty ? own.clearFinalNewline() : own.finalNewline = v == 'on'),
      ),
      gap,
      Row(
        children: [
          Expanded(
            child: _Choice(
              label: 'Tab inserts',
              value: own.hasIndentWithTabs() ? (own.indentWithTabs ? 'tab' : 'space') : '',
              choices: const {'space': 'Spaces', 'tab': 'A tab'},
              inherited: '${inh.indentWithTabs ? 'A tab' : 'Spaces'} (${from('editor.indentStyle')})',
              onChanged: (v) => setState(() => v.isEmpty ? own.clearIndentWithTabs() : own.indentWithTabs = v == 'tab'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Choice(
              label: 'Spaces',
              value: own.hasIndentSize() ? '${own.indentSize}' : '',
              choices: sizes,
              inherited: '${inh.indentSize} (${from('editor.indentSize')})',
              onChanged: (v) => setState(() => v.isEmpty ? own.clearIndentSize() : own.indentSize = int.parse(v)),
            ),
          ),
        ],
      ),
    ];
  }
}

/// A setting that is inherited unless set: its first choice ('') takes it
/// from above, showing what that is.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.choices,
    required this.inherited,
    required this.onChanged,
    this.helper,
  });

  final String label;
  final String? helper;
  final String value;
  final Map<String, String> choices;
  final String inherited;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    key: ValueKey('$label=$value'),
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label, helperText: helper, border: const OutlineInputBorder()),
    items: [
      DropdownMenuItem(
        value: '',
        child: Text('Inherit: $inherited', overflow: TextOverflow.ellipsis),
      ),
      for (final e in choices.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
    ],
    onChanged: (v) => onChanged(v ?? ''),
  );
}
