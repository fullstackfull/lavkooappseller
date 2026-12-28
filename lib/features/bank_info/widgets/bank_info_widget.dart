import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The account the shop is paid into, drawn as the card of its bank: the number large, under it whose it
/// is and at which branch. What has not been given yet is an empty line that says so.
class BankInfoWidget extends StatelessWidget {
  final String? name;
  final String? bank;
  final String? branch;
  final String? accountNo;

  const BankInfoWidget({super.key, this.name, this.bank, this.branch, this.accountNo});

  @override
  Widget build(BuildContext context) {
    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return CustomPaint(
          painter: _FacadePainter(
              colour: palette.accent.withValues(alpha: .24),
              isLeftToRight: Directionality.of(context) == TextDirection.ltr),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Text(getTranslated('bank', context)!, style: LavkooType.note.copyWith(color: palette.secondText)),
            const SizedBox(height: 2),
            Text(_given(context, bank),
                style: LavkooType.words(20, FontWeight.w800, _isGiven(bank) ? palette.text : palette.mutedText)),
            const SizedBox(height: 4),
            Text(_given(context, branch), style: LavkooType.note.copyWith(color: palette.secondText)),
            const SizedBox(height: 40),
            Text(getTranslated('account_number', context)!,
                style: LavkooType.note.copyWith(color: palette.secondText)),
            const SizedBox(height: 4),
            _number(context),
            const SizedBox(height: 20),
            Text(getTranslated('account_holder', context)!,
                style: LavkooType.note.copyWith(color: palette.secondText)),
            const SizedBox(height: 2),
            _isGiven(name)
                ? LavkooNameText(name!, style: LavkooType.label.copyWith(fontSize: 16, color: palette.text))
                : Text(_given(context, name), style: LavkooType.note.copyWith(color: palette.mutedText)),
          ]),
        );
      }),
    );
  }

  bool _isGiven(String? value) => value?.trim().isNotEmpty ?? false;

  String _given(BuildContext context, String? value) =>
      _isGiven(value) ? value! : getTranslated('not_given_yet', context)!;

  Widget _number(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    if (!_isGiven(accountNo)) {
      return Text(_given(context, accountNo), style: LavkooType.title.copyWith(color: palette.mutedText));
    }

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(accountNo!,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            style: LavkooType.figure(26, weight: 400, color: palette.text).copyWith(letterSpacing: 1.6)),
      ),
    );
  }
}

/// The front of a bank, in a few thin lines.
class _FacadePainter extends CustomPainter {
  const _FacadePainter({required this.colour, required this.isLeftToRight});

  final Color colour;
  final bool isLeftToRight;

  static const double _wide = 104;

  @override
  void paint(Canvas canvas, Size size) {
    final double left = isLeftToRight ? size.width - _wide : 0;
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = colour;
    canvas
      ..drawPath(
          Path()
            ..moveTo(left, 40)
            ..lineTo(left + _wide / 2, 6)
            ..lineTo(left + _wide, 40)
            ..close(),
          line)
      ..drawCircle(Offset(left + _wide / 2, 28), 5, line)
      ..drawLine(Offset(left + 6, 48), Offset(left + _wide - 6, 48), line)
      ..drawLine(Offset(left + 6, 108), Offset(left + _wide - 6, 108), line)
      ..drawLine(Offset(left, 116), Offset(left + _wide, 116), line);
    for (int pillar = 0; pillar < 4; pillar++) {
      final double x = left + 16 + pillar * 24;
      canvas
        ..drawLine(Offset(x - 3, 54), Offset(x - 3, 102), line)
        ..drawLine(Offset(x + 3, 54), Offset(x + 3, 102), line);
    }
  }

  @override
  bool shouldRepaint(_FacadePainter old) => old.colour != colour || old.isLeftToRight != isLeftToRight;
}
