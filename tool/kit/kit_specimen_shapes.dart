import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_calendar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ring_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wheel_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The shapes of LAVKOO's own world that carry something: rings, tickets, receipts, stamps, a calendar.
class KitSpecimenShapes extends StatelessWidget {
  const KitSpecimenShapes({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    Widget ticket(String worth, String name, String until, bool isSpent) =>
        LavkooTicketWidget(
          isSpent: isSpent,
          onTap: () {},
          worth: LavkooFigureText(worth,
              size: 34,
              color: isSpent ? palette.mutedText : palette.accentBright),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(name,
                  style: LavkooType.title.copyWith(
                      color: isSpent ? palette.secondText : palette.text)),
              const SizedBox(height: 4),
              Text(until,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
            ],
          ),
        );

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 22,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  LavkooRingWidget(
                    part: .92,
                    before: .8,
                    spoken: '92%',
                    child:
                        LavkooFigureText('92%', size: 34, color: palette.text),
                  ),
                  LavkooRingWidget(
                    part: .38,
                    isOfConcern: true,
                    spoken: '38%',
                    child:
                        LavkooFigureText('38%', size: 34, color: palette.text),
                  ),
                ],
              ),
              ticket('15%', 'RAMADAN15', 'حتى 28 فبراير، 214 مرة', false),
              ticket('40 SAR', 'WELCOME40', 'انتهى في 3 ديسمبر', true),
              LavkooReceiptWidget(
                head: Text('طلب 100259',
                    style: LavkooType.title.copyWith(color: palette.text)),
                lines: const <Widget>[
                  LavkooFactWidget(name: 'مجموع المنتجات', value: '310.00 SAR'),
                  LavkooFactWidget(name: 'التوصيل', value: '18.00 SAR'),
                  LavkooFactWidget(
                      name: 'خصم الرمز RAMADAN15',
                      value: '\u2066-46.50 SAR\u2069'),
                ],
                foot: Row(children: <Widget>[
                  Expanded(
                    child: Text('دُفع بالبطاقة، 22 ديسمبر',
                        style: LavkooType.note
                            .copyWith(color: palette.secondText)),
                  ),
                  const LavkooStampWidget(words: 'مدفوع', size: 84),
                ]),
                total: const LavkooFactWidget(
                    name: 'الإجمالي', value: '281.50 SAR', isStrong: true),
              ),
              LavkooCalendarWidget(
                first: DateTime(2024),
                last: DateTime(2026, 12, 28),
                from: DateTime(2026, 12, 9),
                to: DateTime(2026, 12, 22),
                isSpan: true,
                onChosen: (_, __) {},
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(spacing: 10, children: <Widget>[
                  Expanded(
                    child: LavkooWheelWidget(
                        label: 'hour',
                        isRound: true,
                        values: <String>[
                          for (int hour = 1; hour < 13; hour++) '$hour',
                        ],
                        chosen: 9,
                        onChosen: (_) {}),
                  ),
                  Expanded(
                    child: LavkooWheelWidget(
                        label: 'minute',
                        isRound: true,
                        values: <String>[
                          for (int minute = 0; minute < 60; minute++)
                            '$minute'.padLeft(2, '0'),
                        ],
                        chosen: 30,
                        onChosen: (_) {}),
                  ),
                ]),
              ),
            ],
          )),
    );
  }
}
