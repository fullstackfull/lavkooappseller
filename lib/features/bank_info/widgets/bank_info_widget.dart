import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The account the shop is paid into, drawn as the card of its bank: the number large, under it whose it
/// is and at which branch. A line that has not been given yet says so, and a card without any of them says it once. Of the number only the end is seen until
/// the eye beside it is touched.
class BankInfoWidget extends StatefulWidget {
  final String? name;
  final String? bank;
  final String? branch;
  final String? accountNo;

  /// The number is being written on this page, and is read while it is written.
  final bool isBeingWritten;

  const BankInfoWidget(
      {super.key, this.name, this.bank, this.branch, this.accountNo, this.isBeingWritten = false});

  @override
  State<BankInfoWidget> createState() => _BankInfoWidgetState();
}

class _BankInfoWidgetState extends State<BankInfoWidget> {
  static const int _shownDigits = 4;

  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);
        final bool isAnythingGiven =
            <String?>[widget.bank, widget.branch, widget.accountNo, widget.name].any(_isGiven);

        return CustomPaint(
          painter: _FacadePainter(
              colour: palette.accent.withValues(alpha: .24),
              isLeftToRight: Directionality.of(context) == TextDirection.ltr),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Text(getTranslated('bank', context)!, style: LavkooType.note.copyWith(color: palette.secondText)),
            if (!isAnythingGiven && !widget.isBeingWritten)
              // Three empty lines would say the same thing three times.
              Container(
                constraints: const BoxConstraints(minHeight: 92),
                alignment: AlignmentDirectional.bottomStart,
                padding: const EdgeInsetsDirectional.only(end: _FacadePainter._wide + 12),
                child: Text(getTranslated('no_bank_account_yet', context)!,
                    style: LavkooType.words(18, FontWeight.w800, palette.text)),
              )
            else ...<Widget>[
              const SizedBox(height: 2),
              Text(_given(context, widget.bank),
                  style: LavkooType.words(20, FontWeight.w800, _isGiven(widget.bank) ? palette.text : palette.mutedText)),
              const SizedBox(height: 4),
              Text(_given(context, widget.branch), style: LavkooType.note.copyWith(color: palette.secondText)),
              const SizedBox(height: 40),
              Text(getTranslated('account_number', context)!,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
              const SizedBox(height: 4),
              _number(context),
              const SizedBox(height: 20),
              Text(getTranslated('account_holder', context)!,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
              const SizedBox(height: 2),
              _isGiven(widget.name)
                  ? LavkooNameText(widget.name!, style: LavkooType.label.copyWith(fontSize: 16, color: palette.text))
                  : Text(_given(context, widget.name), style: LavkooType.note.copyWith(color: palette.mutedText)),
            ],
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
    final String number = (widget.accountNo ?? '').trim();
    if (number.isEmpty) {
      return Text(_given(context, null), style: LavkooType.title.copyWith(color: palette.mutedText));
    }
    final bool canBeHidden = !widget.isBeingWritten && number.length > _shownDigits;
    final String shown =
        canBeHidden && !_isOpen ? '•••• ${number.substring(number.length - _shownDigits)}' : number;

    return Row(children: <Widget>[
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(shown,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                style: LavkooType.figure(26, weight: 400, color: palette.text).copyWith(letterSpacing: 1.6)),
          ),
        ),
      ),
      if (canBeHidden)
        LavkooRoundButtonWidget(
          icon: _isOpen ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          label: getTranslated(_isOpen ? 'hide_the_number' : 'show_the_number', context)!,
          size: LavkooShape.touch,
          onTap: () => setState(() => _isOpen = !_isOpen),
        ),
    ]);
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
