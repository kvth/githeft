import 'package:flutter/material.dart';

/// The colours notes and tags can have, by the names stored in the front
/// matter (color: red) and in the notebook's .githeft.yaml; the same names Google
/// Keep's colours are imported as.
const noteColors = ['red', 'orange', 'yellow', 'green', 'teal', 'blue', 'darkblue', 'purple', 'pink', 'brown', 'gray'];

const _light = {
  'red': Color(0xFFF6C1BC),
  'orange': Color(0xFFF8D2A9),
  'yellow': Color(0xFFFBF0A8),
  'green': Color(0xFFD3EDC0),
  'teal': Color(0xFFBFE6DC),
  'blue': Color(0xFFCFE3F2),
  'darkblue': Color(0xFFB3C8E6),
  'purple': Color(0xFFDCC8EC),
  'pink': Color(0xFFF6CFE0),
  'brown': Color(0xFFE3D4C2),
  'gray': Color(0xFFE2E2E2),
};

const _dark = {
  'red': Color(0xFF6E2A2A),
  'orange': Color(0xFF6E4220),
  'yellow': Color(0xFF66581A),
  'green': Color(0xFF2F5230),
  'teal': Color(0xFF1F5450),
  'blue': Color(0xFF27475E),
  'darkblue': Color(0xFF2B3A63),
  'purple': Color(0xFF4A325E),
  'pink': Color(0xFF6A2F4B),
  'brown': Color(0xFF4F4032),
  'gray': Color(0xFF3D3D3D),
};

const _labels = {'darkblue': 'Dark blue'};

/// The colour called [name] in the current theme; null for none or an
/// unknown name.
Color? noteColor(BuildContext context, String name) => noteColorIn(Theme.of(context).brightness, name);

/// The colour called [name] in a theme of [brightness].
Color? noteColorIn(Brightness brightness, String name) => (brightness == Brightness.dark ? _dark : _light)[name];

String colorLabel(String name) => _labels[name] ?? (name.isEmpty ? 'None' : name[0].toUpperCase() + name.substring(1));

/// Lets the user pick a colour; returns its name, '' for none, or null when
/// cancelled.
Future<String?> pickColor(BuildContext context, {String current = '', String title = 'Colour'}) {
  return showDialog<String>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      Widget swatch(String name) {
        final selected = name == current;
        return Tooltip(
          message: colorLabel(name),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.pop(context, name),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: noteColor(context, name) ?? theme.colorScheme.surface,
                border: Border.all(
                  color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              child: name.isEmpty
                  ? Icon(Icons.format_color_reset_outlined, size: 20, color: theme.colorScheme.onSurfaceVariant)
                  : selected
                  ? const Icon(Icons.check, size: 20)
                  : null,
            ),
          ),
        );
      }

      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 300,
          child: Wrap(spacing: 10, runSpacing: 10, children: [swatch(''), for (final c in noteColors) swatch(c)]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
      );
    },
  );
}
