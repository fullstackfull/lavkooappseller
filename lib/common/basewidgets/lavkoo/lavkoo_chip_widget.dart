import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A word that is touched: one of several that may be chosen together, or something in force that a touch takes away again.
class LavkooChipWidget extends StatelessWidget {
  const LavkooChipWidget({
    super.key,
    required this.label,
    required this.onTap,
    this.isChosen = false,
    this.count,
    this.icon,
    this.does,
  });

  final String label;
  final VoidCallback onTap;

  /// Null where nothing is chosen by it.
  final bool? isChosen;

  /// How many things wait behind it, where that is known.
  final int? count;

  /// Before the word: the cross of what is taken away, the plus of what opens.
  final IconData? icon;

  /// What a touch does, for whoever cannot see the [icon].
  final String? does;

  bool get _isLit => isChosen ?? false;

  void _touch() {
    if (!_isLit) LavkooHaptics.selection();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color ink = _isLit ? palette.surface : palette.secondText;
    final bool isCounted = count != null;

    return Semantics(
      selected: isChosen,
      button: true,
      label: lavkooSpoken(<String?>[label, if (isCounted) '$count', does]),
      excludeSemantics: true,
      onTap: _touch,
      child: AnimatedContainer(
        duration: LavkooMotion.of(context).duration,
        curve: LavkooMotion.curve,
        constraints: const BoxConstraints(minHeight: 44),
        decoration: BoxDecoration(
          color: _isLit ? palette.text : palette.fill,
          borderRadius: BorderRadius.circular(LavkooShape.button),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: _touch,
            customBorder: const StadiumBorder(),
            highlightColor: Colors.transparent,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                  start: icon == null ? 17 : 13,
                  end: isCounted ? 6 : 17,
                  top: 6,
                  bottom: 6),
              child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 18, color: ink),
                  const SizedBox(width: 7),
                ],
                Flexible(
                  child: LavkooNameText(label,
                      style: LavkooType.words(14.5, FontWeight.w700, ink)),
                ),
                if (isCounted) ...<Widget>[
                  const SizedBox(width: 9),
                  _Count(count: count!, isLit: _isLit),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.count, required this.isLit});

  final int count;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
          color: isLit ? palette.badge : palette.strongFill,
          borderRadius: BorderRadius.circular(16)),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text('$count',
            textDirection: TextDirection.ltr,
            style: LavkooType.figure(13.5,
                weight: 600, color: isLit ? palette.onBadge : palette.text)),
      ),
    );
  }
}
