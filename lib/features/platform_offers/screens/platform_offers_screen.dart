import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_history_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/agreement_beforehand_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_card_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The platform's discounts that ask this shop to pay a part. The platform pays for each of them until the shop agrees here.
class PlatformOffersScreen extends StatefulWidget {
  const PlatformOffersScreen(
      {super.key, this.controller, this.permissionController});

  /// The ones of the app when none is given.
  final PlatformOffersController? controller;
  final SellerPermissionController? permissionController;

  @override
  State<PlatformOffersScreen> createState() => _PlatformOffersScreenState();
}

class _PlatformOffersScreenState extends State<PlatformOffersScreen> {
  late final PlatformOffersController _controller =
      widget.controller ?? GetIt.instance<PlatformOffersController>();
  late final SellerPermissionController? _permissions =
      widget.permissionController ??
          (GetIt.instance.isRegistered<SellerPermissionController>()
              ? GetIt.instance<SellerPermissionController>()
              : null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('offers_of_the_platform', context)),
      body: ListenableBuilder(
        listenable: Listenable.merge(<Listenable?>[_controller, _permissions]),
        builder: (BuildContext context, _) {
          final PlatformOffersModel? offers = _controller.offers;
          if (offers == null) {
            return _controller.isLoading
                ? const LavkooBonesWidget(
                    height: 260,
                    count: 3,
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 16))
                : LavkooEmptyWidget(
                    scene: LavkooScene.candleOut,
                    title: getTranslated('something_went_wrong', context) ?? '',
                    action: OutlinedButton(
                        onPressed: _controller.load,
                        child: Text(getTranslated('retry', context) ?? '')),
                  );
          }

          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: offers.isOffered
                  ? _page(context, offers)
                  : <Widget>[
                      LavkooEmptyWidget(
                          scene: LavkooScene.ticket,
                          title: getTranslated(
                                  'no_offer_of_the_platform_asks_your_shop_to_pay',
                                  context) ??
                              ''),
                    ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _page(BuildContext context, PlatformOffersModel offers) {
    final SellerPermissionScope scope =
        _permissions?.scope ?? const SellerPermissionScope.unrestricted();

    return <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
        child: Text(
            getTranslated(
                    'the_platform_pays_until_your_shop_agrees', context) ??
                '',
            style: robotoRegular.copyWith(
                fontSize: 14,
                height: 1.6,
                color: LavkooPalette.of(context).mutedText)),
      ),
      if (offers.offers.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.ticket,
          title: getTranslated(
                  'no_offer_of_the_platform_asks_your_shop_to_pay', context) ??
              '',
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        ),
      for (final PlatformOfferModel offer in offers.offers)
        PlatformOfferCardWidget(
          key: ValueKey<String>(offer.key),
          offer: offer,
          isBusy: _controller.busyWith != null,
          onAgree: () => _agree(offer),
          onRefuse: () => offer.shopPaysNow
              ? _stop(offer)
              : _answer(offer, isAgreed: false),
        ),
      AgreementBeforehandWidget(
          controller: _controller, mayChange: !scope.isStaff, onAnswered: _say),
      LavkooRowsWidget(margin: EdgeInsets.zero, children: <Widget>[
        LavkooRowWidget(
          icon: Icons.history_rounded,
          title: getTranslated('history_of_your_answers', context) ?? '',
          note:
              getTranslated('every_answer_with_who_gave_it_and_when', context),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) =>
                      PlatformOffersHistoryScreen(controller: _controller))),
        ),
      ]),
    ];
  }

  /// Agreeing costs the shop money, so what it comes to is said once more before it is done.
  Future<void> _agree(PlatformOfferModel offer) async {
    final bool? isAgreed = await showLavkooSheet<bool>(
      context,
      (BuildContext context) => LavkooSheetWidget(
        title: getTranslated('agree_to_pay_this_part', context) ?? '',
        actions: <Widget>[
          CustomButtonWidget(
            btnTxt: getTranslated('cancel', context),
            backgroundColor: LavkooPalette.of(context).surfaceAlt,
            fontColor: LavkooPalette.of(context).text,
            onTap: () => Navigator.pop(context),
          ),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(getTranslated('i_agree', context) ?? '')),
        ],
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: <Widget>[
              Text(PlatformOfferWords.nameOf(context, offer),
                  style: robotoBold.copyWith(
                      fontSize: 16, color: LavkooPalette.of(context).text)),
              Text(
                <String>[
                  PlatformOfferWords.shareOf(context, offer.shopPercent),
                  if (offer.shopPaysOfEachHundredSold != null)
                    PlatformOfferWords.ofEachHundred(
                        context, offer.shopPaysOfEachHundredSold!),
                  getTranslated(
                          'agreeing_holds_from_the_next_order', context) ??
                      '',
                ].join('\n'),
                style: robotoRegular.copyWith(
                    fontSize: 14.5,
                    height: 1.7,
                    color: LavkooPalette.of(context).mutedText),
              ),
            ]),
      ),
    );
    if (isAgreed ?? false) await _answer(offer, isAgreed: true);
  }

  void _stop(PlatformOfferModel offer) => LavkooAskWidget.show(
        context,
        title: getTranslated('stop_paying_for_it', context) ?? '',
        note:
            getTranslated('stopping_holds_from_the_next_order', context) ?? '',
        action: getTranslated('stop_paying_for_it', context) ?? '',
        onYes: () => _answer(offer, isAgreed: false),
      );

  Future<void> _answer(PlatformOfferModel offer,
          {required bool isAgreed}) async =>
      _say(await _controller.answer(offer, isAgreed: isAgreed));

  void _say(OfferOutcome outcome) {
    if (!mounted || (!outcome.isDone && outcome.words == null)) return;
    showCustomSnackBarWidget(
      getTranslated(
          outcome.words ?? 'your_answer_is_saved_and_holds_from_the_next_order',
          context),
      context,
      isError: !outcome.isDone,
      sanckBarType: outcome.isDone ? SnackBarType.success : SnackBarType.error,
    );
  }
}
