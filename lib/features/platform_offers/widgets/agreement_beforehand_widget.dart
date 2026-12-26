import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/agree_beforehand_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What the shop agreed to beforehand for offers to come. Everyone who answers offers reads it; the account holder gives it and ends it.
class AgreementBeforehandWidget extends StatelessWidget {
  const AgreementBeforehandWidget(
      {super.key,
      required this.controller,
      required this.mayChange,
      required this.onAnswered});

  final PlatformOffersController controller;
  final bool mayChange;
  final ValueChanged<OfferOutcome> onAnswered;

  @override
  Widget build(BuildContext context) {
    final StandingAgreementModel? agreed = controller.offers?.agreedBeforehand;
    final bool isBusy = controller.busyWith != null;
    final TextStyle quiet = robotoRegular.copyWith(
        fontSize: 13.5,
        height: 1.6,
        color: LavkooPalette.of(context).mutedText);

    return LavkooGroupWidget(
      title: getTranslated('agree_beforehand', context) ?? '',
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: <Widget>[
            Text(getTranslated('agree_beforehand_what_it_means', context) ?? '',
                style: quiet),
            if (agreed != null)
              Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LavkooFactWidget(
                        name: getTranslated(
                                'the_most_your_shop_pays_of_a_discount',
                                context) ??
                            '',
                        value: '${plainNumber(agreed.shopPercentUpTo)}%'),
                    LavkooFactWidget(
                        name: getTranslated('the_largest_discount', context) ??
                            '',
                        value: '${plainNumber(agreed.discountPercentUpTo)}%'),
                    LavkooFactWidget(
                        name: getTranslated('until', context) ?? '',
                        value: DayNames.day(context, agreed.until)),
                    Text(
                        PlatformOfferWords.whoAnswered(
                            context, agreed.answered),
                        style: quiet),
                  ]),
            if (!mayChange)
              Text(
                  getTranslated(
                          'only_the_account_holder_can_do_this', context) ??
                      '',
                  style: quiet)
            else ...<Widget>[
              OutlinedButton(
                onPressed: isBusy ? null : () => _agree(context, agreed),
                child: Text(getTranslated(
                        agreed == null ? 'set_the_bounds' : 'change_the_bounds',
                        context) ??
                    ''),
              ),
              if (agreed != null)
                TextButton(
                  style: TextButton.styleFrom(
                      foregroundColor: LavkooPalette.of(context).error,
                      minimumSize: const Size.fromHeight(LavkooShape.touch)),
                  onPressed: isBusy ? null : () => _end(context),
                  child:
                      Text(getTranslated('end_this_agreement', context) ?? ''),
                ),
            ],
          ]),
    );
  }

  Future<void> _agree(
      BuildContext context, StandingAgreementModel? agreed) async {
    final OfferOutcome? outcome = await showLavkooSheet<OfferOutcome>(
        context,
        (_) =>
            AgreeBeforehandSheetWidget(controller: controller, agreed: agreed));
    if (outcome != null) onAnswered(outcome);
  }

  void _end(BuildContext context) => LavkooAskWidget.show(
        context,
        title: getTranslated('end_this_agreement', context) ?? '',
        note: getTranslated('end_this_agreement_what_it_means', context) ?? '',
        action: getTranslated('end_this_agreement', context) ?? '',
        onYes: () async => onAnswered(await controller.endTheAgreement()),
      );
}
