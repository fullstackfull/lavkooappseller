import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_period_enum.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// For which days the requests are shown: every choice with the leaf of a calendar on which its days are
/// lit.
class RefundPeriodSheetWidget extends StatelessWidget {
  const RefundPeriodSheetWidget({super.key, required this.chosen});

  final RefundPeriod chosen;

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('refund_period', context)!,
        child: Column(children: <Widget>[
          for (final RefundPeriod period in RefundPeriod.values)
            _Period(
              period: period,
              isChosen: period == chosen,
              onTap: () {
                LavkooHaptics.selection();
                Navigator.pop(context, period);
              },
            ),
        ]),
      );
}

class _Period extends StatelessWidget {
  const _Period(
      {required this.period, required this.isChosen, required this.onTap});

  final RefundPeriod period;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      selected: isChosen,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: isChosen
              ? BoxDecoration(
                  color: palette.fill,
                  borderRadius: BorderRadius.circular(LavkooShape.input),
                  border: Border.all(color: palette.strongBorder))
              : null,
          child: Row(children: <Widget>[
            CustomPaint(
              size: const Size(50, 38),
              painter: _Leaf(period, palette),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(getTranslated(period.word, context)!,
                  style: LavkooType.label.copyWith(
                      fontSize: 15.5,
                      color: isChosen ? palette.text : palette.secondText)),
            ),
            if (isChosen)
              Icon(Icons.check_rounded, size: 22, color: palette.accent),
          ]),
        ),
      ),
    );
  }
}

/// Four weeks of seven dots. The days of the period burn.
class _Leaf extends CustomPainter {
  const _Leaf(this.period, this.palette);

  final RefundPeriod period;
  final LavkooPalette palette;

  static const int _days = 7;
  static const int _weeks = 4;

  /// The day that stands for today.
  static const int _today = 17;
  static const int _from = 9;
  static const int _to = 18;

  bool _isLit(int day) => switch (period) {
        RefundPeriod.all => true,
        RefundPeriod.today => day == _today,
        RefundPeriod.thisWeek => day ~/ _days == _today ~/ _days,
        RefundPeriod.thisMonth => day > 1 && day < _days * _weeks - 2,
        RefundPeriod.chosenDays => day >= _from && day <= _to,
      };

  bool _isAnEnd(int day) =>
      period == RefundPeriod.chosenDays && (day == _from || day == _to);

  @override
  void paint(Canvas canvas, Size size) {
    final double wide = size.width / _days;
    final double high = size.height / _weeks;
    for (int day = 0; day < _days * _weeks; day++) {
      final Offset middle =
          Offset((day % _days + .5) * wide, (day ~/ _days + .5) * high);
      final bool isLit = _isLit(day);
      if (_isAnEnd(day)) {
        canvas.drawCircle(
            middle,
            4.2,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4
              ..color = palette.accent);
      }
      canvas.drawCircle(middle, isLit ? 2.3 : 1.5,
          Paint()..color = isLit ? palette.accent : palette.strongBorder);
    }
  }

  @override
  bool shouldRepaint(_Leaf old) =>
      old.period != period || old.palette != palette;
}
