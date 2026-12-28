import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The rules of a password as the five tumblers of a lock: each falls into its place as it is met while one types, and the lock is
/// whole once all of them are.
class PassView extends StatelessWidget {
  const PassView({super.key});

  static const double _lock = 62;

  @override
  Widget build(BuildContext context) {
    final AuthController typed = Provider.of<AuthController>(context);
    final Map<String, bool> rules = <String, bool>{
      '8_or_more_character': typed.lengthCheck,
      '1_number': typed.numberCheck,
      '1_upper_case': typed.uppercaseCheck,
      '1_lower_case': typed.lowercaseCheck,
      '1_special_character': typed.spatialCheck,
    };

    return LavkooGrowWidget(
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(spacing: 16, children: <Widget>[
          _lockOf(context, rules.values.toList()),
          Expanded(
            child: Wrap(spacing: 14, runSpacing: 5, children: <Widget>[
              for (final MapEntry<String, bool> rule in rules.entries)
                _rule(context, getTranslated(rule.key, context)!,
                    isMet: rule.value),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _lockOf(BuildContext context, List<bool> met) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isWhole = !met.contains(false);
    final Duration falls = LavkooMotion.isReducedByDevice(context)
        ? Duration.zero
        : LavkooMotion.lightOut;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _lock,
        child: Stack(fit: StackFit.expand, children: <Widget>[
          for (final (int at, bool isMet) in met.indexed)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: isMet ? 1 : 0),
              duration: falls,
              curve: LavkooMotion.open,
              builder: (_, double fallen, __) => CustomPaint(
                painter: _Tumbler(
                    at: at,
                    of: met.length,
                    fallen: fallen,
                    open: palette.strongBorder,
                    shut: palette.successMark),
              ),
            ),
          Icon(isWhole ? Icons.verified_user_outlined : Icons.lock_outline,
              size: 24, color: isWhole ? palette.success : palette.mutedText),
        ]),
      ),
    );
  }

  Widget _rule(BuildContext context, String words, {required bool isMet}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      checked: isMet,
      child: Row(mainAxisSize: MainAxisSize.min, spacing: 5, children: <Widget>[
        Icon(isMet ? Icons.check_rounded : Icons.circle_outlined,
            size: isMet ? 16 : 10,
            color: isMet ? palette.success : palette.mutedText),
        Flexible(
          child: Text(words,
              style: LavkooType.note.copyWith(
                  fontSize: 13.5,
                  color: isMet ? palette.success : palette.secondText)),
        ),
      ]),
    );
  }
}

/// One arc of the lock. It stands a little outside until its rule is met.
class _Tumbler extends CustomPainter {
  const _Tumbler(
      {required this.at,
      required this.of,
      required this.fallen,
      required this.open,
      required this.shut});

  final int at;
  final int of;
  final double fallen;
  final Color open;
  final Color shut;

  static const double _width = 5;
  static const double _between = .2;

  @override
  void paint(Canvas canvas, Size size) {
    final double part = 2 * math.pi / of;
    final double inset = _width / 2 + 4 * fallen;
    canvas.drawArc(
        (Offset.zero & size).deflate(inset),
        -math.pi / 2 + at * part + _between / 2,
        part - _between,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = _width
          ..color = Color.lerp(open, shut, fallen)!);
  }

  @override
  bool shouldRepaint(_Tumbler old) =>
      old.fallen != fallen || old.open != open || old.shut != shut;
}
