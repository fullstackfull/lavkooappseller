import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_answer_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_quantity_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_skyline_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stock_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_waiting_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The parts of the kit that pages are filled with, once each, with figures that are nobody's.
class KitSpecimenMore extends StatelessWidget {
  const KitSpecimenMore({super.key});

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
            const LavkooNightPanelWidget(
              child: LavkooMainFigureWidget(
                  name: 'الرصيد القابل للسحب',
                  value: 'SAR 12,480.50',
                  note: 'يصل خلال يومين'),
            ),
            LavkooWaitingWidget(
              figure: '13',
              words: 'طلبًا بانتظار قبولك',
              onTap: () {},
              after: <LavkooCountPillWidget>[
                LavkooCountPillWidget(
                    figure: '1,204', words: 'بانتظار التجهيز', onTap: () {}),
                LavkooCountPillWidget(
                    figure: '2', words: 'طلبات استرداد', onTap: () {}),
              ],
            ),
            const LavkooNothingWaitsWidget(words: 'لا شيء بانتظارك هنا'),
            LavkooStageWidget(
              buttons: <Widget>[
                LavkooRoundButtonWidget(
                    icon: Icons.format_list_bulleted_rounded,
                    label: 'list',
                    onTap: () {}),
              ],
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LavkooStageNameWidget('المبيعات', note: '145 طلبًا'),
                  LavkooCountWidget('186,252,500SYP'),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 14,
              children: <Widget>[
                for (final LavkooUrgency urgency in LavkooUrgency.values)
                  LavkooUrgencyMark(urgency),
                LavkooNameText('Lavkoo Trading Co.',
                    style: LavkooType.note.copyWith(color: palette.secondText)),
              ],
            ),
            LavkooStageWidget(
              child: LavkooSkylineWidget(
                label: 'sales',
                chosen: 24,
                onChosen: (_) {},
                written: (double most) => 'SAR ${most.round()},000',
                bars: <LavkooBar>[
                  for (int day = 0; day < 31; day++)
                    LavkooBar(
                      value: day > 24 ? null : 3 + (day * 7) % 11,
                      before: 4 + (day * 5) % 8,
                      wentBack: day > 24 ? null : (day * 3) % 5 * .3,
                      spoken: '$day',
                      name: switch (day) {
                        0 => '1 ديسمبر',
                        15 => '16 ديسمبر',
                        30 => '31 ديسمبر',
                        _ => null,
                      },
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
                  LavkooSegmentsWidget<int>(segments: const <int, String>{
                    0: 'اليوم',
                    1: 'هذا الأسبوع',
                    2: 'هذا الشهر'
                  }, chosen: 1, onChosen: (_) {}),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: <Widget>[
                        for (final (int product, int left, String? note)
                            in <(int, int, String?)>[
                          (1, 32, null),
                          (2, 4, 'ينفد خلال 6 أيام'),
                          (3, 0, null),
                        ])
                          LavkooStockNicheWidget(
                            product: product,
                            left: left,
                            limit: 10,
                            name: 'صابون للاستحمام القطن',
                            brand: 'Amberleaf',
                            note: note,
                            onTap: () {},
                            onMore: () {},
                          ),
                      ],
                    ),
                  ),
                  Row(spacing: 10, children: <Widget>[
                    for (final (
                          LavkooBottle bottle,
                          double level,
                          LavkooLevel state
                        ) in <(LavkooBottle, double, LavkooLevel)>[
                      (LavkooBottle.jar, .6, LavkooLevel.plenty),
                      (LavkooBottle.pump, .9, LavkooLevel.plenty),
                      (LavkooBottle.square, 0, LavkooLevel.gone),
                    ])
                      Expanded(
                        child: LavkooNicheWidget(
                          height: 128,
                          child: LavkooBottleWidget(
                              bottle: bottle, level: level, state: state),
                        ),
                      ),
                  ]),
                  LavkooQuantityWidget(
                      quantity: 12, words: 'قطع في المخزن', onChanged: (_) {}),
                  LavkooSwipeRowWidget(
                    towardsEnd: LavkooSwipeAct(
                        icon: Icons.check_rounded,
                        label: 'اقبل',
                        onDone: () {}),
                    towardsStart: LavkooSwipeAct(
                        icon: Icons.call_outlined,
                        label: 'اتصل',
                        isForward: false,
                        onDone: () {}),
                    child: Container(
                      height: 84,
                      alignment: Alignment.center,
                      decoration:
                          LavkooShape.paper(context, corner: LavkooShape.stage),
                      child: Text('طلب 100259',
                          style:
                              LavkooType.label.copyWith(color: palette.text)),
                    ),
                  ),
                  Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                    for (final (String status, String text)
                        in <(String, String)>[
                      ('pending', 'بانتظار القبول'),
                      ('confirmed', 'مؤكد'),
                      ('processing', 'يُجهّز'),
                      ('out_for_delivery', 'مع المندوب'),
                      ('delivered', 'وصل'),
                      ('canceled', 'ملغي'),
                    ])
                      LavkooPillWidget.ofOrder(context,
                          status: status, text: text),
                  ]),
                  LavkooFiguresWidget(
                      margin: EdgeInsets.zero,
                      figures: <LavkooFigure>[
                        LavkooFigure(
                            name: 'المبيعات',
                            value: 'SAR 8,737.61',
                            icon: Icons.payments_outlined,
                            onTap: () {}),
                        const LavkooFigure(name: 'الطلبات', value: '184'),
                        LavkooFigure(
                            name: 'المرتجعات',
                            value: '12',
                            color: palette.error),
                        const LavkooFigure(
                            name: 'متوسط التجهيز', value: 'يومان'),
                      ]),
                  const LavkooGroupWidget(
                    title: 'المبالغ',
                    margin: EdgeInsets.zero,
                    child: Column(children: <Widget>[
                      LavkooFactWidget(
                          name: 'مجموع المنتجات', value: 'SAR 310.00'),
                      LavkooFactWidget(name: 'طريقة الدفع', value: 'بطاقة'),
                      LavkooFactWidget(
                          name: 'المجموع', value: 'SAR 318.00', isStrong: true),
                    ]),
                  ),
                  LavkooRowsWidget(
                    title: 'المتجر',
                    margin: EdgeInsets.zero,
                    children: <Widget>[
                      LavkooRowWidget(
                          icon: Icons.storefront_outlined,
                          title: 'بيانات المتجر',
                          note: 'الاسم والشعار والعنوان',
                          onTap: () {}),
                      LavkooRowWidget(
                          icon: Icons.lock_outline_rounded,
                          title: 'الأمان',
                          onTap: () {}),
                    ],
                  ),
                  const LavkooNoticeWidget(
                      icon: Icons.info_outline_rounded,
                      title: 'المتجر متوقف',
                      margin: EdgeInsets.zero,
                      child: Text('لا يصلك أي طلب جديد حتى تعيد فتحه.')),
                  CustomButtonWidget(btnTxt: 'احفظ', onTap: () {}),
                  CustomButtonWidget(
                      btnTxt: 'لاحقًا',
                      backgroundColor: palette.mutedText,
                      onTap: () {}),
                  const CustomButtonWidget(btnTxt: 'لا يمكن بعد'),
                  const Center(child: LavkooRingsWidget()),
                ],
              ),
            ),
            LavkooChoicesWidget(
              choices: const <int, String>{
                0: 'الكل',
                1: 'بانتظارك',
                2: 'مؤكدة',
                3: 'مع المندوب'
              },
              counts: const <int, int>{0: 2979, 1: 66, 2: 55, 3: 66},
              chosen: 1,
              onChosen: (_) {},
            ),
            LavkooSectionTitleWidget(
                title: 'الأكثر مبيعًا',
                note: 'آخر ثلاثين يومًا',
                onViewAll: () {}),
            const LavkooBonesWidget(of: LavkooBones.stage, height: 230),
            const LavkooBonesWidget(of: LavkooBones.niches, height: 128),
            const LavkooBonesWidget(of: LavkooBones.row, count: 2),
            const LavkooEmptyWidget(
                scene: LavkooScene.bagEmpty,
                title: 'لا توجد طلبات بعد',
                note: 'يظهر هنا كل طلب جديد لحظة وصوله.'),
            const Padding(
              padding: EdgeInsets.all(16),
              child: LavkooAnswerWidget.done(
                  title: 'قُبل الطلب', note: 'انتقل إلى التجهيز.'),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: LavkooAnswerWidget.refused(
                  title: 'لم يُقبل الطلب', note: 'أُلغي من العميل قبل قليل.'),
            ),
            LavkooSheetWidget(
              title: 'طلب 100259',
              actions: <Widget>[
                FilledButton(onPressed: () {}, child: const Text('اقبل الطلب')),
              ],
              child: const Text('محتوى الورقة'),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                for (final LavkooScene scene in LavkooScene.values)
                  LavkooSceneWidget(scene, size: 96),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: <Widget>[
                for (final LavkooStrip strip in LavkooStrip.values)
                  LavkooStripWidget(strip, height: 88, level: .6),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
