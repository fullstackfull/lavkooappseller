import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_day_bars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_delta_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_goal_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_heat_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_lamp_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_road_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_toast_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/widgets/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Every part of the kit once, with figures that are nobody's.
class KitSpecimen extends StatelessWidget {
  const KitSpecimen({super.key});

  static const List<double> _days = <double>[
    7.1, 6.8, 5.2, 5.4, 5.5, 8.4, 5.7, 8.1, 7.3, 6, 6.1, 5.6, 5.8, 7.5, //
  ];

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(children: <Widget>[
                Expanded(
                    child: Text('اليوم',
                        style: LavkooType.pageTitle
                            .copyWith(color: palette.text))),
                LavkooRoundButtonWidget(
                    icon: Icons.notifications_none_rounded,
                    label: 'bell',
                    count: 3,
                    onTap: () {}),
              ]),
            ),
            LavkooStageWidget(
              buttons: <Widget>[
                LavkooRoundButtonWidget(
                    icon: Icons.north_east_rounded,
                    label: 'open',
                    look: LavkooRoundLook.lamp,
                    onTap: () {}),
              ],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('مبيعات اليوم', style: LavkooType.label),
                  const SizedBox(height: 6),
                  LavkooCountWidget('SAR 8,737.61',
                      markColor: LavkooPalette.dark.warning),
                  const SizedBox(height: 10),
                  const Row(children: <Widget>[
                    LavkooDeltaWidget(
                        change: 27.2, words: '27.2%', against: 'عن أمس'),
                  ]),
                  const SizedBox(height: 14),
                  LavkooDayBarsWidget(
                    label: 'days',
                    chosen: 13,
                    onChosen: (_) {},
                    bars: <LavkooBar>[
                      for (final (int index, double day) in _days.indexed)
                        LavkooBar(
                            value: day,
                            before: index.isEven ? day * .8 : day * 1.05,
                            spoken: '$day',
                            name: switch (index) {
                              0 => '13 ديسمبر',
                              7 => '20 ديسمبر',
                              13 => 'اليوم',
                              _ => null,
                            }),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: <Widget>[
                  const LavkooGoalWidget(part: .84, spoken: '84%'),
                  Row(spacing: 9, children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: LavkooLampCardWidget(
                          figure: '66',
                          words: 'طلبًا تنتظر قبولك',
                          onTap: () {}),
                    ),
                    const Expanded(
                      flex: 4,
                      child: LavkooPaneWidget(
                          child: SizedBox(height: 109, child: Text('pane'))),
                    ),
                  ]),
                  LavkooPaneWidget(
                    child: LavkooRoadWidget(
                      stops: <LavkooStop>[
                        for (final (String name, String count)
                            in <(String, String)>[
                          ('بانتظارك', '66'),
                          ('مؤكد', '55'),
                          ('يُجهّز', '58'),
                          ('مع المندوب', '66'),
                          ('وصل', '2,384'),
                        ])
                          LavkooStop(name: name, count: count, onTap: () {}),
                      ],
                      exits: <LavkooStop>[
                        LavkooStop(name: 'ملغاة', count: '230', onTap: () {}),
                        LavkooStop(
                            name: 'لم تُسلّم', count: '57', onTap: () {}),
                        LavkooStop(name: 'مرتجعة', count: '120', onTap: () {}),
                      ],
                    ),
                  ),
                  LavkooPaneWidget(
                    child: LavkooLevelsWidget(parts: <LavkooLevelPart>[
                      LavkooLevelPart(
                          level: LavkooLevel.plenty,
                          count: 1736,
                          figure: '1,736',
                          name: 'كافية',
                          onTap: () {}),
                      LavkooLevelPart(
                          level: LavkooLevel.low,
                          count: 100,
                          figure: '100',
                          name: 'كادت تنفد',
                          onTap: () {}),
                      LavkooLevelPart(
                          level: LavkooLevel.gone,
                          count: 170,
                          figure: '170',
                          name: 'نفدت',
                          onTap: () {}),
                    ]),
                  ),
                  LavkooPaneWidget(
                    child: LavkooHeatWidget(
                      firstHour: 8,
                      days: const <String>[
                        'الأحد',
                        'الاثنين',
                        'الثلاثاء',
                        'الأربعاء',
                        'الخميس',
                        'الجمعة',
                        'السبت',
                      ],
                      hours: <List<int>>[
                        for (int day = 0; day < 7; day++)
                          <int>[
                            for (int hour = 0; hour < 24; hour++)
                              hour < 8 ? 0 : (day * 7 + hour * 11) % 13,
                          ],
                      ],
                      tell: (int day, int hour, int orders) =>
                          'الأربعاء الساعة 11، $orders طلبًا',
                    ),
                  ),
                  Row(spacing: 9, children: <Widget>[
                    for (final LavkooState state in LavkooState.values)
                      LavkooStateMark(state, size: 24),
                    const LavkooSparkWidget(values: _days),
                    const LavkooSparkWidget(values: _days, isBars: true),
                  ]),
                  const LavkooToastWidget(
                      text: 'قُبل الطلب', action: 'تراجع', onAction: null),
                  const LavkooToastWidget(
                      text: 'رفض الخادم الطلب', kind: LavkooToastKind.refused),
                  FilledButton(
                      onPressed: () {}, child: const Text('اقبل الطلب')),
                  OutlinedButton(onPressed: () {}, child: const Text('لاحقًا')),
                ],
              ),
            ),
            LavkooNavBarWidget(
              currentIndex: 1,
              onTap: (_) {},
              places: const <LavkooNavPlace>[
                LavkooNavPlace(
                    icon: Icons.dashboard_outlined, label: 'الرئيسية'),
                LavkooNavPlace(
                    icon: Icons.receipt_long_outlined,
                    label: 'الطلبات',
                    count: 66),
                LavkooNavPlace(
                    icon: Icons.point_of_sale_rounded, label: 'نقطة بيع'),
                LavkooNavPlace(
                    icon: Icons.sanitizer_outlined, label: 'المنتجات'),
                LavkooNavPlace(icon: Icons.menu_rounded, label: 'المزيد'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
