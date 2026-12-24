import 'package:flutter/material.dart';

/// What a menu item shows: [icon] before its [label], to find it at a
/// glance, and [trailing] after it. The icon has the label's colour, which
/// dims it with a disabled item; destructive ones, like delete, have it in
/// the error colour.
class MenuEntry extends StatelessWidget {
  const MenuEntry(this.icon, this.label, {super.key, this.trailing, this.checked = false, this.destructive = false});

  final IconData icon;
  final String label;
  final Widget? trailing;

  /// Shows a check mark at the end, for what is on.
  final bool checked;

  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final end = trailing ?? (checked ? Icon(Icons.check, size: 18, color: colors.primary) : null);
    return Row(
      children: [
        Icon(icon, size: 20, color: destructive ? colors.error : DefaultTextStyle.of(context).style.color),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        if (end != null) ...[const SizedBox(width: 12), end],
      ],
    );
  }
}
