import 'dart:convert';

import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../state.dart';
import '../widgets/note_actions.dart' show showError;

/// Spell checking: whether the editor checks, in which languages, the
/// dictionaries on the device (English comes with the app, the others are
/// downloaded), and the words the open notebook takes as right.
class SpellingScreen extends StatefulWidget {
  const SpellingScreen({super.key});

  @override
  State<SpellingScreen> createState() => _SpellingScreenState();
}

class _SpellingScreenState extends State<SpellingScreen> {
  List<Dictionary> _dictionaries = const [];
  List<String> _words = const [];
  String? _error;
  final _busy = <String>{};
  final _filter = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.listDictionaries(ListDictionariesRequest());
      var words = const <String>[];
      if (state.current case final nb?) {
        try {
          final file = await state.api.getFile(GetFileRequest(notebookId: nb.id, path: '.githeft-words'));
          words = [
            for (final l in const LineSplitter().convert(utf8.decode(file.data)))
              if (l.trim().isNotEmpty && !l.startsWith('#')) l.trim(),
          ];
        } catch (_) {
          // No words yet.
        }
      }
      if (mounted) {
        setState(() {
          _dictionaries = res.dictionaries;
          _words = words;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  /// The dictionary for a language tag like de-DE: the one of that name,
  /// else that of the language alone, as the core finds it.
  Dictionary? _dictionaryFor(String tag) {
    final t = tag.replaceAll('_', '-').toLowerCase();
    return _dictionaries.where((d) => d.code.toLowerCase() == t).firstOrNull ??
        _dictionaries.where((d) => d.code.toLowerCase() == t.split('-').first).firstOrNull;
  }

  String _name(String tag) => _dictionaryFor(tag)?.name ?? tag;

  /// The languages to show: one a dictionary.
  List<String> _shownLanguages(List<String> tags) {
    final seen = <String>{};
    return [
      for (final t in tags)
        if (seen.add(_dictionaryFor(t)?.code ?? t)) t,
    ];
  }

  /// A language the notes are checked in, marked when it cannot be: when
  /// there is no dictionary for it, or one that is not downloaded, which a
  /// tap downloads.
  Widget _languageChip(String tag, {VoidCallback? onDeleted}) {
    final theme = Theme.of(context);
    final d = _dictionaryFor(tag);
    // Unmarked until the dictionaries are known.
    if (_dictionaries.isEmpty || (d != null && d.installed)) {
      return Chip(label: Text(_name(tag)), onDeleted: onDeleted);
    }
    if (d == null) {
      return Tooltip(
        message: 'There is no dictionary for $tag, so its spelling is not checked.',
        child: Chip(
          avatar: Icon(Icons.block, size: 18, color: theme.colorScheme.error),
          label: Text('$tag · no dictionary'),
          onDeleted: onDeleted,
        ),
      );
    }
    final busy = _busy.contains(d.code);
    return Tooltip(
      message: 'Not checked until its dictionary is downloaded.',
      child: InputChip(
        avatar: busy
            ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(Icons.download, size: 18, color: theme.colorScheme.error),
        label: Text('${d.name} · not downloaded'),
        onPressed: busy ? null : () => _install(d),
        onDeleted: onDeleted,
      ),
    );
  }

  Future<void> _install(Dictionary d) async {
    setState(() => _busy.add(d.code));
    try {
      final state = AppScope.read(context);
      await state.api.installDictionary(InstallDictionaryRequest(code: d.code), options: state.long);
      await _load();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(d.code));
    }
  }

  Future<void> _remove(Dictionary d) async {
    setState(() => _busy.add(d.code));
    try {
      await AppScope.read(context).api.removeDictionary(RemoveDictionaryRequest(code: d.code));
      await _load();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy.remove(d.code));
    }
  }

  Future<void> _removeWord(String word) async {
    final state = AppScope.read(context);
    try {
      final res = await state.api.addWord(AddWordRequest(notebookId: state.current!.id, word: word, remove: true));
      if (mounted) setState(() => _words = res.words);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _addLanguage() async {
    final installed = _dictionaries.where((d) => d.installed).toList();
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Add a language'),
        children: [
          for (final d in installed)
            SimpleDialogOption(onPressed: () => Navigator.pop(context, d.code), child: Text(d.name)),
          const Padding(padding: EdgeInsets.fromLTRB(24, 8, 24, 0), child: Text('Download more dictionaries below.')),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    final state = AppScope.read(context);
    final current = state.spellLanguagesFromDevice ? <String>[] : [...state.spellLanguages];
    if (!current.contains(picked)) await state.setSpellLanguages([...current, picked]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final filter = _filter.text.trim().toLowerCase();
    final shown = [
      for (final d in _dictionaries)
        if (filter.isEmpty || d.name.toLowerCase().contains(filter) || d.code.toLowerCase().contains(filter)) d,
    ];
    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Spelling')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Check spelling'),
            subtitle: const Text(
              'Words the dictionaries do not know get a red dotted line. Code, links, addresses, #tags, '
              'words in capitals and words with digits are left out.',
            ),
            value: state.spellCheck,
            onChanged: state.setSpellCheck,
          ),
          section('Languages'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              state.spellLanguagesFromDevice
                  ? 'The device\'s languages, unless a note (lang: in its front matter) or its folder '
                        '(spelling: languages in .githeft.yaml) names others. A word is right when one of them knows it.'
                  : 'Unless a note (lang: in its front matter) or its folder (spelling: languages in .githeft.yaml) '
                        'names others. A word is right when one of them knows it.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final l in _shownLanguages(state.spellLanguages))
                  _languageChip(
                    l,
                    onDeleted: state.spellLanguagesFromDevice
                        ? null
                        : () => state.setSpellLanguages([
                            for (final o in state.spellLanguages)
                              if (o != l) o,
                          ]),
                  ),
                ActionChip(avatar: const Icon(Icons.add, size: 18), label: const Text('Add'), onPressed: _addLanguage),
                if (!state.spellLanguagesFromDevice)
                  TextButton(
                    onPressed: () => state.setSpellLanguages(const []),
                    child: const Text('Use the device\'s'),
                  ),
              ],
            ),
          ),
          if (state.current case final nb?) ...[
            section('Words of ${nb.name}'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _words.isEmpty
                    ? 'None yet. Words added from the editor go into .githeft-words, which syncs with the notebook.'
                    : 'Taken as right in this notebook, on every device that syncs it (.githeft-words).',
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (_words.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final w in _words) InputChip(label: Text(w), onDeleted: () => _removeWord(w))],
                ),
              ),
          ],
          section('Dictionaries'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'From github.com/wooorm/dictionaries, each under its own licence. English (US) comes with the app.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _filter,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Find a language',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (_error case final e?) Padding(padding: const EdgeInsets.all(16), child: Text(e)),
          for (final d in shown)
            ListTile(
              title: Text(d.name),
              subtitle: Text(
                [
                  d.code,
                  if (d.bundled) 'comes with the app',
                  if (d.installed && !d.bundled) '${(d.size.toInt() / (1 << 20)).toStringAsFixed(1)} MB',
                ].join(' · '),
              ),
              trailing: _busy.contains(d.code)
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : d.bundled
                  ? null
                  : d.installed
                  ? IconButton(tooltip: 'Remove', icon: const Icon(Icons.delete_outline), onPressed: () => _remove(d))
                  : IconButton(tooltip: 'Download', icon: const Icon(Icons.download), onPressed: () => _install(d)),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
