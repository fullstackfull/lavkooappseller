import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';

/// A row that is on or off. The whole of it is pressed, not only the switch at its end.
class LavkooSwitchRowWidget extends StatelessWidget {
  const LavkooSwitchRowWidget({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.note,
  });

  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final ValueChanged<bool>? onChanged = this.onChanged;

    return MergeSemantics(
      child: LavkooRowWidget(
        title: title,
        icon: icon,
        note: note,
        trailing: Switch(value: value, onChanged: onChanged),
        onTap: onChanged == null ? null : () => onChanged(!value),
      ),
    );
  }
}
