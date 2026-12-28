import 'package:flutter/material.dart';

import '../markdown/code_highlight.dart';
import '../screens/code_languages_screen.dart';
import '../state.dart';
import 'markdown_controller.dart';
import 'menu_entry.dart';

/// The toolbar's code block button: a tap starts a code block in the
/// language picked last; held (or right-clicked) it offers the languages of
/// Settings → Editing, for a new block or for the one the cursor is in.
class CodeBlockButton extends StatelessWidget {
  const CodeBlockButton({super.key, required this.controller});

  final MarkdownController controller;

  static const _other = '\u0000other', _edit = '\u0000edit';

  @override
  Widget build(BuildContext context) {
    final last = AppScope.of(context).lastCodeLanguage;
    final name = last.isEmpty ? null : languageName(last) ?? last;
    // The tooltip only for the mouse: holding the button opens the menu,
    // which a tooltip shown by holding would get in the way of.
    return Tooltip(
      message: name == null ? 'Code block (hold for a language)' : 'Code block in $name (hold for another language)',
      triggerMode: TooltipTriggerMode.manual,
      child: GestureDetector(
        onLongPress: () => _menu(context),
        onSecondaryTap: () => _menu(context),
        child: IconButton(
          icon: const Icon(Icons.data_object),
          visualDensity: VisualDensity.compact,
          onPressed: () => controller.codeBlock(last),
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context) async {
    final state = AppScope.read(context);
    final block = controller.codeBlockAt(controller.selection.baseOffset);
    final current = block?.language ?? state.lastCodeLanguage;
    final box = context.findRenderObject() as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final at = box.localToGlobal(Offset.zero, ancestor: overlay);
    final colors = Theme.of(context).colorScheme;
    Widget? fenceName(String l, String name) => l.toLowerCase() == name.toLowerCase()
        ? null
        : Text(
            l,
            style: TextStyle(color: colors.onSurfaceVariant, fontFamily: monoFont, fontFamilyFallback: monoFallback),
          );
    final picked = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(at & box.size, Offset.zero & overlay.size),
      items: [
        if (block != null) const PopupMenuItem(enabled: false, height: 32, child: Text('Language of this code block')),
        PopupMenuItem(
          value: '',
          child: MenuEntry(Icons.notes, 'No language', checked: current.isEmpty),
        ),
        for (final l in state.codeLanguages)
          if (languageName(l) ?? l case final name)
            PopupMenuItem(
              value: l,
              child: MenuEntry(
                Icons.code,
                name,
                checked: l == current,
                trailing: l == current ? null : fenceName(l, name),
              ),
            ),
        const PopupMenuDivider(),
        const PopupMenuItem(value: _other, child: MenuEntry(Icons.search, 'Other language…')),
        const PopupMenuItem(value: _edit, child: MenuEntry(Icons.edit_outlined, 'Change this list…')),
      ],
    );
    if (picked == null || !context.mounted) return;
    if (picked == _edit) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const CodeLanguagesScreen()));
      return;
    }
    final language = picked == _other ? await pickCodeLanguage(context) : picked;
    if (language == null) return;
    if (block == null || !controller.setCodeBlockLanguage(language)) controller.codeBlock(language);
    await state.setLastCodeLanguage(language);
  }
}

/// Asks for a language for code blocks among all those that are
/// highlighted, found by any of their names; or any other name typed.
Future<String?> pickCodeLanguage(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _LanguagePicker());

class _LanguagePicker extends StatefulWidget {
  const _LanguagePicker();

  @override
  State<_LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends State<_LanguagePicker> {
  final _query = TextEditingController();
  final _all = codeLanguages;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _query.text.trim().toLowerCase();
    bool named(({String id, String name, List<String> aliases}) l, bool Function(String) test) =>
        test(l.id.toLowerCase()) || test(l.name.toLowerCase()) || l.aliases.any((a) => test(a.toLowerCase()));
    // Those a name of which is the query first, then those one starts with
    // it, then the rest that have it.
    final found = q.isEmpty
        ? _all
        : [
            ..._all.where((l) => named(l, (n) => n == q)),
            ..._all.where((l) => !named(l, (n) => n == q) && named(l, (n) => n.startsWith(q))),
            ..._all.where((l) => !named(l, (n) => n.startsWith(q)) && named(l, (n) => n.contains(q))),
          ];
    final typed = _query.text.trim();
    final custom = typed.isNotEmpty && !typed.contains(RegExp(r'\s')) && languageId(typed) == null;
    return AlertDialog(
      title: const Text('Language of code blocks'),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: SizedBox(
        width: 420,
        height: 480,
        child: Column(
          children: [
            TextField(
              controller: _query,
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Python, js, C++, …',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (found.isNotEmpty) {
                  Navigator.pop(context, found.first.id);
                } else if (custom) {
                  Navigator.pop(context, typed);
                }
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: found.length + (custom ? 1 : 0),
                itemBuilder: (context, i) {
                  if (custom && i == found.length) {
                    return ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: Text('Use “$typed”'),
                      subtitle: const Text('Not coloured, but named after the fence'),
                      onTap: () => Navigator.pop(context, typed),
                    );
                  }
                  final l = found[i];
                  return ListTile(
                    dense: true,
                    title: Text(l.name),
                    subtitle: Text(
                      [l.id, ...l.aliases].join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFamily: monoFont,
                        fontFamilyFallback: monoFallback,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, l.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    );
  }
}
