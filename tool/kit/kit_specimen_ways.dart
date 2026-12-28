import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chart_list_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_shares_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stepper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tick_tiles_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What goes on: the way of one order, what happened to it, the goods in it, what customers gave and wrote.
class KitSpecimenWays extends StatefulWidget {
  const KitSpecimenWays({super.key});

  @override
  State<KitSpecimenWays> createState() => _KitSpecimenWaysState();
}

class _KitSpecimenWaysState extends State<KitSpecimenWays> {
  final TextEditingController _searched = TextEditingController();
  int _pieces = 2;

  @override
  void dispose() {
    _searched.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 22,
          children: <Widget>[
            CustomSearchFieldWidget(
              controller: _searched,
              hint: 'رقم الطلب أو الاسم أو الجوال',
              prefix: '',
              iconPressed: () {},
              isFilter: true,
              filterAction: () {},
            ),
            LavkooCardWidget(
              child: Column(spacing: 18, children: <Widget>[
                Row(children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        LavkooFigureText('102999',
                            size: 20, weight: 450, color: palette.text),
                        Text('زياد تستاني، 5 قطع',
                            style: LavkooType.note
                                .copyWith(color: palette.mutedText)),
                      ],
                    ),
                  ),
                  const LavkooPhotoStackWidget(
                      urls: <String>['', '', ''], count: 5),
                ]),
                LavkooJourneyWidget.ofOrder(context, 'confirmed'),
                CustomButtonWidget(btnTxt: 'ابدأ التجهيز', onTap: () {}),
              ]),
            ),
            LavkooJourneyWidget.ofOrder(context, 'pending'),
            LavkooJourneyWidget.ofOrder(context, 'delivered'),
            LavkooJourneyWidget.ofOrder(context, 'canceled'),
            const LavkooJourneyWidget(at: 1, steps: <LavkooStep>[
              LavkooStep(icon: Icons.edit_outlined, name: 'المنتج'),
              LavkooStep(icon: Icons.sell_outlined, name: 'السعر والمخزون'),
              LavkooStep(icon: Icons.image_outlined, name: 'الصور'),
            ]),
            LavkooCardWidget(
              child: LavkooHistoryWidget(happenings: <LavkooHappening>[
                LavkooHappening(
                    name: 'وصل الطلب',
                    when: 'اليوم، 10:48 ص',
                    icon: LavkooState.waiting.icon),
                LavkooHappening(
                    name: 'قبِله المتجر',
                    when: 'اليوم، 10:52 ص',
                    note: 'سارة، المتجر',
                    icon: LavkooState.confirmed.icon),
                LavkooHappening(
                    name: 'يُجهَّز الآن',
                    when: 'اليوم، 11:05 ص',
                    icon: LavkooState.prepared.icon,
                    happened: LavkooHappened.last),
                LavkooHappening(
                    name: 'خارج للتوصيل',
                    icon: LavkooState.onTheRoad.icon,
                    happened: LavkooHappened.ahead),
                LavkooHappening(
                    name: 'وصل إلى العميل',
                    icon: LavkooState.delivered.icon,
                    happened: LavkooHappened.ahead),
              ]),
            ),
            LavkooCardWidget(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: <Widget>[
                LavkooProductRowWidget(
                    url: '',
                    name: 'ماء ورد من لونارا باي',
                    brand: 'Lunara Bay',
                    note: 'قطعتان، الواحدة 96.00 SAR',
                    figure: '192.00 SAR',
                    onTap: () {}),
                const Divider(height: 1, indent: 86, endIndent: 16),
                LavkooProductRowWidget(
                    url: '',
                    name: 'Kohlune Rose water shampoo 1074',
                    note: 'بيع منه 8',
                    warning: 'ينفد خلال 6 أيام',
                    figure: '75.50 SAR',
                    onTap: () {}),
              ]),
            ),
            LavkooCardWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: <Widget>[
                  Row(spacing: 12, children: <Widget>[
                    Text('4.3',
                        style: LavkooType.figure(40, color: palette.text)),
                    const LavkooStarsWidget(rating: 4.3, size: 20),
                  ]),
                  const LavkooSharesWidget(shares: <LavkooShare>[
                    LavkooShare(name: 'ممتاز', part: .72, figure: '72%'),
                    LavkooShare(name: 'جيد', part: .18, figure: '18%'),
                    LavkooShare(name: 'ضعيف', part: .1, figure: '10%'),
                  ]),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                LavkooStepperWidget(
                    quantity: _pieces,
                    most: 5,
                    onChanged: (int now) => setState(() => _pieces = now)),
                LavkooChipWidget(label: 'وردي', isChosen: true, onTap: () {}),
                LavkooChipWidget(label: 'مرجاني', count: 4, onTap: () {}),
                LavkooChipWidget(
                    label: 'هذا الأسبوع',
                    icon: Icons.close_rounded,
                    does: 'كل الأيام',
                    isChosen: null,
                    onTap: () {}),
                const LavkooBusyMarkWidget(),
              ],
            ),
            const Column(spacing: 6, children: <Widget>[
              LavkooBubbleWidget(
                  isMine: false,
                  isLastOfRun: false,
                  child: Text('السلام عليكم، متى يصل الطلب؟')),
              LavkooBubbleWidget(
                  isMine: false, when: '10:48', child: Text('رقمه 102999')),
              LavkooBubbleWidget(
                  isMine: true,
                  when: '10:52',
                  child: Text('وعليكم السلام، يخرج اليوم مع المندوب.')),
            ]),
            LavkooChoicesWidget<String>(
              padding: EdgeInsets.zero,
              chosen: 'pending',
              choices: const <String, String>{
                'all': 'الكل',
                'pending': 'بانتظارك',
                'confirmed': 'مؤكد',
                'processing': 'قيد التجهيز',
              },
              counts: const <String, int>{'all': 14, 'pending': 3},
              onChosen: (_) {},
            ),
            LavkooTickTilesWidget(ticks: <LavkooTick>[
              LavkooTick(
                  name: 'مدفوع',
                  icon: Icons.payments_outlined,
                  isOn: true,
                  onChanged: (_) {}),
              LavkooTick(
                  name: 'لم يُدفع بعد',
                  icon: Icons.hourglass_empty_rounded,
                  isOn: false,
                  onChanged: (_) {}),
            ]),
            LavkooPaperWidget(
              padding: const EdgeInsets.all(16),
              onTap: () {},
              child: const LavkooPriceWidget(
                  now: 'SAR 76.00',
                  before: 'SAR 80.00',
                  off: '-5 %',
                  size: 26,
                  isInLine: true),
            ),
            LavkooDeedSheetWidget(
              title: 'إلغاء الطلب 102999؟',
              action: 'ألغِ الطلب',
              done: 'أُلغي الطلب',
              refused: 'لم يُلغَ الطلب',
              isGrave: true,
              onDeed: () async => null,
              child: const Text('يُخبَر العميل بذلك، ولا يمكن الرجوع عنه.'),
            ),
            const LavkooSwipeHintWidget(
                list: 'specimen',
                padding: EdgeInsets.zero,
                words: 'اسحب الطلب نحو النهاية لقبوله، ونحو البداية للاتصال.'),
            LavkooKeyWidget(marks: <String, Color>{
              'هذا الشهر': palette.successMark,
              'الشهر الماضي': palette.before,
            }),
            const LavkooCardWidget(
              child: LavkooChartListWidget(
                order: 'الأحدث أولًا',
                lines: <LavkooChartLine>[
                  LavkooChartLine(
                      name: 'الاثنين 28 ديسمبر',
                      figure: '0.00 SAR',
                      note: '0 طلب'),
                  LavkooChartLine(
                      name: 'الأحد 27 ديسمبر',
                      figure: '1,919.80 SAR',
                      note: '9 طلبات'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
