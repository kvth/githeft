import 'package:flutter/material.dart';

/// Lets the user pick one of the notebook's tags [all], or type a new one;
/// the note's own tags [taken] are left out. Returns the tag without #, or
/// null when cancelled.
Future<String?> pickTag(BuildContext context, {required List<String> all, List<String> taken = const []}) async {
  final controller = TextEditingController();
  final skip = {for (final t in taken) t.toLowerCase()};
  final res = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Add tag'),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      content: SizedBox(
        width: 400,
        height: 360,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final typed = controller.text.trim().replaceFirst(RegExp('^#'), '');
            final lower = typed.toLowerCase();
            final offer = all.where((t) => !skip.contains(t.toLowerCase()) && t.toLowerCase().contains(lower)).toList();
            // Those that start with what is typed first.
            offer.sort((a, b) {
              final sa = a.toLowerCase().startsWith(lower), sb = b.toLowerCase().startsWith(lower);
              return sa == sb ? a.toLowerCase().compareTo(b.toLowerCase()) : (sa ? -1 : 1);
            });
            final exists = all.any((t) => t.toLowerCase() == lower);
            final create = typed.isNotEmpty && !exists && !typed.contains(RegExp(r'[\s,]'));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'Find or create a tag', prefixIcon: Icon(Icons.search)),
                  onSubmitted: (_) {
                    if (create) {
                      Navigator.pop(context, typed);
                    } else if (offer.isNotEmpty) {
                      Navigator.pop(context, offer.first);
                    }
                  },
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      if (create)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.add),
                          title: Text('Create “$typed”'),
                          onTap: () => Navigator.pop(context, typed),
                        ),
                      for (final t in offer)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.label_outline),
                          title: Text(t),
                          onTap: () => Navigator.pop(context, t),
                        ),
                      if (!create && offer.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            typed.isEmpty
                                ? 'No tags yet. Type one to create it.'
                                : exists
                                ? 'The note has this tag already.'
                                : 'Tags have no spaces or commas.',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    ),
  );
  controller.dispose();
  return res;
}
