import 'package:flutter/material.dart';

import '../markdown/code_highlight.dart';
import '../state.dart';
import '../widgets/code_languages.dart';

/// The languages the code block button offers when held, in their order:
/// added, removed and dragged into place.
class CodeLanguagesScreen extends StatelessWidget {
  const CodeLanguagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final languages = state.codeLanguages;
    Future<void> add() async {
      final l = await pickCodeLanguage(context);
      if (l == null) return;
      await state.setCodeLanguages([...languages.where((o) => o != l), l]);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Code block languages'),
        actions: [
          IconButton(
            tooltip: 'Back to the languages it came with',
            icon: const Icon(Icons.restore),
            onPressed: () => state.setCodeLanguages(AppState.defaultCodeLanguages),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add a language',
        onPressed: add,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Holding the code block button below the text offers these, in this order; a tap starts a code '
              'block in the one picked last. Drag them to sort them.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: languages.isEmpty
                ? const Center(child: Text('None: the button offers only other languages'))
                : ReorderableListView(
                    buildDefaultDragHandles: false,
                    padding: const EdgeInsets.only(bottom: 88),
                    onReorder: (from, to) {
                      final list = [...languages];
                      final l = list.removeAt(from);
                      list.insert(to > from ? to - 1 : to, l);
                      state.setCodeLanguages(list);
                    },
                    children: [
                      for (final (i, l) in languages.indexed)
                        ListTile(
                          key: ValueKey(l),
                          title: Text(languageName(l) ?? l),
                          subtitle: Text(
                            languageId(l) == null ? '$l (not coloured)' : l,
                            style: TextStyle(fontFamily: monoFont, fontFamilyFallback: monoFallback),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Remove',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => state.setCodeLanguages([...languages]..removeAt(i)),
                              ),
                              ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
