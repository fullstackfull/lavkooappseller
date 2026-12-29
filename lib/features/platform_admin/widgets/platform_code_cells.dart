import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The code of an authenticator as the wheels of a lock: a window for every digit, lit as soon as it stands there.
///
/// The field the code is typed into lies over them unseen, so that the keyboard, pasting and a screen reader meet the same
/// field as everywhere else.
class PlatformCodeCells extends StatelessWidget {
  const PlatformCodeCells(
      {super.key,
      required this.controller,
      required this.focusNode,
      required this.field,
      this.isWrong = false});

  final TextEditingController controller;
  final FocusNode focusNode;
  final Widget field;
  final bool isWrong;

  static const int _digits = PlatformSecondFactorInput.codeLength;
  static const double _height = 60;
  static const double _gap = 7;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: 1.5)
            .scale(_height),
        child: Stack(children: <Widget>[
          Positioned.fill(
            child: ExcludeSemantics(
              child: ListenableBuilder(
                listenable:
                    Listenable.merge(<Listenable>[controller, focusNode]),
                builder: (BuildContext context, _) => _wheels(),
              ),
            ),
          ),
          Positioned.fill(
            child: Opacity(
                opacity: 0,
                alwaysIncludeSemantics: true,
                child: Center(child: field)),
          ),
        ]),
      );

  Widget _wheels() {
    final String typed = controller.text;

    return Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int at = 0; at < _digits; at++) ...<Widget>[
            if (at > 0) SizedBox(width: at == _digits ~/ 2 ? _gap * 2.4 : _gap),
            Expanded(
              child: _Wheel(
                digit: at < typed.length ? typed[at] : '',
                isNext: focusNode.hasFocus && at == typed.length,
                isWrong: isWrong && typed.isEmpty,
              ),
            ),
          ],
        ]);
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel(
      {required this.digit, required this.isNext, required this.isWrong});

  final String digit;
  final bool isNext;
  final bool isWrong;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final bool isLit = digit.isNotEmpty;
    final Color edge = isLit
        ? light.lampEdge
        : isWrong
            ? palette.errorMark
            : isNext
                ? palette.accent
                : palette.strongBorder;

    return AnimatedContainer(
      duration: LavkooMotion.of(context).duration,
      curve: LavkooMotion.curve,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: isLit
            ? light.lampGradient
            : LavkooLight.lampOf(<Color>[
                palette.surfaceAlt,
                palette.surface,
                palette.surfaceAlt
              ]),
        borderRadius: BorderRadius.circular(LavkooShape.input),
        border: Border.all(color: edge, width: isNext ? 2 : 1),
      ),
      child: Text(digit,
          textScaler:
              MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
          style: LavkooType.figure(26, weight: 500, color: light.onLamp)),
    );
  }
}
