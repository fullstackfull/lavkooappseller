import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_life_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearance_config_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/awning_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/day_hours_widget.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The window of the shop during its sale: its awning rolls out when the sale opens, and in its light
/// stands what comes off, from when until when, and at which hours of the day.
class SaleWindowWidget extends StatelessWidget {
  const SaleWindowWidget(
      {super.key,
      required this.sale,
      required this.onTurn,
      required this.onTerms});

  final ClearanceSaleController sale;

  /// Hears whether the sale is to be open.
  final ValueChanged<bool> onTurn;
  final VoidCallback onTerms;

  /// How far the awning hangs out above the window.
  static const double _overTheWindow = 6;

  @override
  Widget build(BuildContext context) {
    final bool isOpen = sale.clearanceConfigModel?.isActive == 1;

    return Stack(children: <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: _overTheWindow),
        child: LavkooStageWidget(
          litBy: isOpen,
          padding: const EdgeInsetsDirectional.fromSTEB(20, 66, 20, 16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (sale.clearanceConfigModel?.id == null)
                  _WithoutTerms(onTerms: onTerms)
                else
                  _Terms(sale: sale, onTerms: onTerms),
                const SizedBox(height: 18),
                LavkooSwitchFieldWidget(
                  title: getTranslated('active_clearance_sale_offer', context)!,
                  note: getTranslated(
                      'show_your_offer_in_the_store_details', context)!,
                  value: isOpen,
                  isStrong: true,
                  onChanged: onTurn,
                ),
              ]),
        ),
      ),
      Positioned(
          top: 0,
          left: 16 - AwningWidget.overTheSides,
          right: 16 - AwningWidget.overTheSides,
          child: AwningWidget(isOut: isOpen)),
    ]);
  }
}

/// Before the first sale: the terms come first, and the way to them.
class _WithoutTerms extends StatelessWidget {
  const _WithoutTerms({required this.onTerms});

  final VoidCallback onTerms;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(getTranslated('please_setup_the_configuration_first', context)!,
            style: LavkooType.title
                .copyWith(color: LavkooPalette.of(context).text)),
        const SizedBox(height: 14),
        FilledButton(
            onPressed: onTerms,
            child: Text(getTranslated('setup_offer_logic', context)!)),
      ]);
}

class _Terms extends StatelessWidget {
  const _Terms({required this.sale, required this.onTerms});

  final ClearanceSaleController sale;
  final VoidCallback onTerms;

  String _hours(BuildContext context) {
    if (sale.selectedOfferActiveType != 2) {
      return getTranslated('always_active', context)!;
    }
    String hour(String? written) =>
        lavkooApart(DayNames.hour(context, DayHoursWidget.read(written)));

    return '${getTranslated('every_day', context)}: ${hour(sale.offerStartTime)} – ${hour(sale.offerEndTime)}';
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOpen = sale.clearanceConfigModel?.isActive == 1;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Expanded(child: _Off(terms: sale.clearanceConfigModel!)),
            LavkooRoundButtonWidget(
                icon: Icons.edit_outlined,
                label: getTranslated('setup_offer_logic', context)!,
                onTap: onTerms),
          ]),
          const SizedBox(height: 16),
          LavkooLifeWidget(
              from: sale.startDate, to: sale.endDate, isQuiet: !isOpen),
          const SizedBox(height: 18),
          if (sale.selectedOfferActiveType == 2)
            DayHoursWidget(from: sale.offerStartTime, to: sale.offerEndTime)
          else
            const DayHoursWidget(from: null, to: null),
          const SizedBox(height: 4),
          Text(_hours(context),
              style: LavkooType.note
                  .copyWith(fontSize: 13, color: palette.mutedText)),
        ]);
  }
}

/// What comes off: one share for all, or each product its own.
class _Off extends StatelessWidget {
  const _Off({required this.terms});

  final ClearanceConfigModel terms;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOneForAll = terms.discountType != 'product_wise';

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
              getTranslated(
                  isOneForAll ? 'flat_discount' : 'discount', context)!,
              style: LavkooType.label.copyWith(color: palette.secondText)),
          if (isOneForAll)
            LavkooCountWidget(
                AmountInWords.percent(plainNumber(terms.discountAmount?.toDouble()), language: AmountInWords.languageOf(context)),
                size: 54,
                markColor: palette.accentBright)
          else
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(getTranslated('product_wise_discount', context)!,
                  style: LavkooType.words(27, FontWeight.w800, palette.text)),
            ),
        ]);
  }
}
