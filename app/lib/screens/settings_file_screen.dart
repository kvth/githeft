import 'dart:async';

import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../markdown/code_highlight.dart' show monoFallback, monoFont;
import '../state.dart';
import '../widgets/note_actions.dart';
import '../widgets/paragraph_clicks.dart';
import '../widgets/settings_text.dart';

/// A folder's .githeft.yaml as text ([folder] empty: the notebook's root):
/// a template of recommended settings when there is none, help on the
/// setting at the cursor with its values to pick, settings to add, and
/// what is wrong, checked while typing.
class SettingsFileScreen extends StatefulWidget {
  const SettingsFileScreen({super.key, required this.folder, this.notebookId});

  final String folder;

  /// The notebook; null for the open one.
  final String? notebookId;

  @override
  State<SettingsFileScreen> createState() => _SettingsFileScreenState();
}

class _SettingsFileScreenState extends State<SettingsFileScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  SettingsFile? _file;
  String _saved = '';
  List<SettingsProblem> _problems = const [];
  SettingLine? _line;
  Timer? _checkTimer;
  String? _error;
  bool _busy = false;

  bool get _root => widget.folder.isEmpty;
  bool get _dirty => _file != null && (_text.text != _saved || !_file!.exists);

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_file == null && _error == null) _load();
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final f = await state.api.getSettingsFile(
        GetSettingsFileRequest(notebookId: widget.notebookId ?? state.current!.id, folder: widget.folder),
      );
      if (!mounted) return;
      setState(() {
        _file = f;
        _saved = f.text;
        _problems = f.problems;
      });
      _text.text = f.text;
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  String? _lastText;

  void _changed() {
    final line = settingAt(_text.text, _text.selection.baseOffset);
    if (line?.key != _line?.key || line?.commented != _line?.commented || line?.start != _line?.start) {
      setState(() => _line = line);
    }
    if (_text.text == _lastText) return;
    _lastText = _text.text;
    setState(() {});
    _checkTimer?.cancel();
    _checkTimer = Timer(const Duration(milliseconds: 500), _check);
  }

  Future<void> _check() async {
    final state = AppScope.read(context);
    final text = _text.text;
    try {
      final f = await state.api.checkSettingsFile(
        CheckSettingsFileRequest(notebookId: widget.notebookId ?? state.current!.id, folder: widget.folder, text: text),
      );
      if (mounted && _text.text == text) setState(() => _problems = f.problems);
    } catch (_) {}
  }

  Future<void> _save() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final f = await state.api.saveSettingsFile(
        SaveSettingsFileRequest(
          notebookId: widget.notebookId ?? state.current!.id,
          folder: widget.folder,
          text: _text.text,
        ),
      );
      await state.reloadNotebooks();
      state.changedIn(widget.notebookId ?? state.current!.id);
      if (!mounted) return;
      setState(() {
        _file = f;
        _saved = f.text;
        _problems = f.problems;
      });
      if (_text.text != f.text) _text.text = f.text;
      messenger.showSnackBar(SnackBar(content: Text(f.exists ? 'Saved ${f.path}' : 'Removed ${f.path}')));
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _edit((String, int) result) {
    final (text, at) = result;
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
    _focus.requestFocus();
  }

  SettingsKey? _keyOf(String key) {
    final keys = _file?.keys ?? const <SettingsKey>[];
    for (var k = key; k.isNotEmpty; k = k.contains('.') ? k.substring(0, k.lastIndexOf('.')) : '') {
      final found = keys.where((s) => s.key == k).firstOrNull;
      if (found != null) return found;
    }
    return null;
  }

  void _jumpTo(int line) {
    final lines = _text.text.split('\n');
    var at = 0;
    for (var i = 0; i < line - 1 && i < lines.length; i++) {
      at += lines[i].length + 1;
    }
    _text.selection = TextSelection.collapsed(offset: at.clamp(0, _text.text.length));
    _focus.requestFocus();
  }

  Future<void> _add() async {
    final keys = [
      for (final k in _file!.keys)
        if (!k.section && k.key != 'version' && (_root || !k.rootOnly)) k,
    ];
    final picked = await showModalBottomSheet<SettingsKey>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(title: Text('Add a setting'), subtitle: Text('It goes in with a recommended value')),
          for (final k in keys)
            ListTile(
              title: Text(
                k.key,
                style: const TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback),
              ),
              subtitle: Text(k.help, maxLines: 3, overflow: TextOverflow.ellipsis),
              trailing: Text(k.example.trim().split('\n').first),
              onTap: () => Navigator.pop(context, k),
            ),
        ],
      ),
    );
    if (picked == null) return;
    _edit(addSetting(_text.text, picked.key, picked.example));
  }

  Future<bool> _leave() async {
    if (!_dirty || _text.text == _saved && !_file!.exists) return true;
    return confirm(context, title: 'Discard changes?', text: '${_file!.path} is not saved.', action: 'Discard');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = _file;
    final fatal = _problems.any((p) => p.fatal);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _leave() && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(file?.path ?? '.githeft.yaml'),
          actions: [
            if (file != null) ...[
              IconButton(tooltip: 'Add a setting', icon: const Icon(Icons.add), onPressed: _busy ? null : _add),
              TextButton(
                onPressed: _busy || fatal || !_dirty ? null : _save,
                child: Text(file.exists ? 'Save' : 'Create'),
              ),
            ],
          ],
        ),
        body: file == null
            ? Center(
                child: _error != null
                    ? Padding(padding: const EdgeInsets.all(16), child: Text(_error!))
                    : const CircularProgressIndicator(),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!file.exists)
                    Material(
                      color: theme.colorScheme.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'There is no ${file.path} yet. This template has recommended settings: remove the # '
                          'before one to use it, or tap one for help. Create saves it.',
                        ),
                      ),
                    ),
                  Expanded(
                    child: ParagraphClicks(
                      controller: _text,
                      child: TextField(
                        controller: _text,
                        focusNode: _focus,
                        expands: true,
                        maxLines: null,
                        minLines: null,
                        keyboardType: TextInputType.multiline,
                        autocorrect: false,
                        enableSuggestions: false,
                        textAlignVertical: TextAlignVertical.top,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFamily: monoFont,
                          fontFamilyFallback: monoFallback,
                        ),
                        decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.4),
                    child: Material(
                      color: theme.colorScheme.surfaceContainer,
                      child: SafeArea(
                        top: false,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final p in _problems)
                                InkWell(
                                  onTap: p.line > 0 ? () => _jumpTo(p.line) : null,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          p.fatal ? Icons.error_outline : Icons.warning_amber,
                                          size: 18,
                                          color: p.fatal ? theme.colorScheme.error : theme.colorScheme.tertiary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(p.line > 0 ? 'Line ${p.line}: ${p.message}' : p.message)),
                                      ],
                                    ),
                                  ),
                                ),
                              _Help(
                                line: _line,
                                spec: _line == null ? null : _keyOf(_line!.key),
                                root: _root,
                                onValue: (v) => _edit(setSetting(_text.text, _line!, v)),
                                onUse: () {
                                  final at = _text.selection.baseOffset;
                                  final before = _text.text.length;
                                  final text = uncommentSetting(_text.text, _line!);
                                  _edit((text, (at - (before - text.length)).clamp(0, text.length)));
                                },
                                onAdd: _add,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Help on the setting at the cursor, with its values to pick.
class _Help extends StatelessWidget {
  const _Help({
    required this.line,
    required this.spec,
    required this.root,
    required this.onValue,
    required this.onUse,
    required this.onAdd,
  });

  final SettingLine? line;
  final SettingsKey? spec;
  final bool root;
  final ValueChanged<String> onValue;
  final VoidCallback onUse, onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final line = this.line, spec = this.spec;
    if (line == null || spec == null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              line == null
                  ? 'Put the cursor on a setting for help, or add one.'
                  : '${line.key} is no setting Githeft knows.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add a setting')),
        ],
      );
    }
    // Bullets need quotes in YAML.
    final values = [for (final v in spec.values) v == '-' || v == '*' || v == '+' ? "'$v'" : v];
    final isEntry = line.key != spec.key; // like a tag below tags.colors
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          spec.key,
          style: theme.textTheme.titleSmall?.copyWith(fontFamily: monoFont, fontFamilyFallback: monoFallback),
        ),
        const SizedBox(height: 4),
        Text(spec.help),
        if (spec.defaultValue.isNotEmpty && !spec.section)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Without it: ${spec.defaultValue}', style: theme.textTheme.bodySmall),
          ),
        if (spec.rootOnly && !root)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Only counts in the notebook root\'s .githeft.yaml.',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (line.commented) FilledButton.tonal(onPressed: onUse, child: const Text('Use this setting')),
            if (!spec.section && !isEntry)
              for (final v in values)
                ChoiceChip(
                  label: Text(v),
                  selected: !line.commented && line.value.split(' #').first.trim() == v,
                  onSelected: (_) => onValue(v),
                ),
          ],
        ),
      ],
    );
  }
}
