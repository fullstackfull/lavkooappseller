import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A round button that says what it does to whoever cannot see the picture on it, never smaller than a
/// finger.
class LavkooIconButtonWidget extends StatelessWidget {
  const LavkooIconButtonWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isBusy = false,
    this.isDimmed = false,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isBusy;

  /// Shown as out of reach while a tap still says why.
  final bool isDimmed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color ink = color ?? LavkooPalette.of(context).primary;

    return IconButton(
      tooltip: label,
      onPressed: isBusy ? null : onTap,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(LavkooShape.touch),
        backgroundColor: ink.withValues(alpha: .07),
      ),
      icon: isBusy
          ? LavkooBusyMarkWidget(color: ink)
          : Icon(icon,
              size: 21, color: isDimmed ? ink.withValues(alpha: .4) : ink),
    );
  }
}
