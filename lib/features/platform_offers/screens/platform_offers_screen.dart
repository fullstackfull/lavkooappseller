import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_history_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/agreement_beforehand_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/hundred_sold_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_card_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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

  /// The offer that was answered on this page a moment ago: its stamp comes down before the eyes of the seller.
  String? _justAnswered;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  String _said(String key) => getTranslated(key, context) ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: _said('offers_of_the_platform')),
      body: ListenableBuilder(
        listenable: Listenable.merge(<Listenable?>[_controller, _permissions]),
        builder: (BuildContext context, _) {
          final PlatformOffersModel? offers = _controller.offers;
          if (offers == null) return _notReadYet();

          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: offers.isOffered ? _page(offers) : <Widget>[_nothing()],
            ),
          );
        },
      ),
    );
  }

  Widget _notReadYet() {
    final String? why = _controller.isLoading ? null : _controller.whyNotRead;

    return LavkooUnreadWidget(
      why: why == null ? null : _said(why),
      again: _controller.load,
      waiting: const LavkooBonesWidget(
          height: 420, count: 2, padding: EdgeInsets.fromLTRB(16, 8, 16, 16)),
    );
  }

  Widget _nothing() => LavkooEmptyWidget(
        scene: LavkooScene.ticket,
        title: _said('no_offer_of_the_platform_asks_your_shop_to_pay'),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      );

  List<Widget> _page(PlatformOffersModel offers) {
    final SellerPermissionScope scope =
        _permissions?.scope ?? const SellerPermissionScope.unrestricted();
    bool isWaiting(PlatformOfferModel offer) =>
        offer.state == PlatformOfferState.waiting;
    final List<PlatformOfferModel> waiting = <PlatformOfferModel>[
      ...offers.offers.where(isWaiting)
    ];
    final List<PlatformOfferModel> answered = <PlatformOfferModel>[
      ...offers.offers.where((PlatformOfferModel offer) => !isWaiting(offer)),
    ];

    return <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
        child: Text(_said('the_platform_pays_until_your_shop_agrees'),
            style: LavkooType.note.copyWith(
                height: 1.6, color: LavkooPalette.of(context).mutedText)),
      ),
      if (offers.offers.isEmpty) _nothing(),
      for (final PlatformOfferModel offer in waiting) _invitation(offer),
      if (waiting.isNotEmpty && answered.isNotEmpty)
        LavkooSectionTitleWidget(
            title: _said('offers_answered'),
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 12)),
      for (final PlatformOfferModel offer in answered) _invitation(offer),
      AgreementBeforehandWidget(
          controller: _controller, mayChange: !scope.isStaff, onAnswered: _say),
      LavkooRowsWidget(margin: EdgeInsets.zero, children: <Widget>[
        LavkooRowWidget(
          icon: Icons.history_rounded,
          title: _said('history_of_your_answers'),
          note: _said('every_answer_with_who_gave_it_and_when'),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) =>
                      PlatformOffersHistoryScreen(controller: _controller))),
        ),
      ]),
    ];
  }

  Widget _invitation(PlatformOfferModel offer) => PlatformOfferCardWidget(
        key: ValueKey<String>(offer.key),
        offer: offer,
        isBusy: _controller.busyWith != null,
        isJustAnswered: _justAnswered == offer.key,
        onAgree: () => _agree(offer),
        onRefuse: () =>
            offer.shopPaysNow ? _stop(offer) : _answer(offer, isAgreed: false),
      );

  /// Agreeing costs the shop money, so what it comes to is said once more before it is done.
  Future<void> _agree(PlatformOfferModel offer) async {
    final bool? isAgreed = await showLavkooSheet<bool>(
        context, (_) => _BeforeTheYes(offer: offer));
    if (isAgreed ?? false) await _answer(offer, isAgreed: true);
  }

  void _stop(PlatformOfferModel offer) => LavkooAskWidget.show(
        context,
        title: _said('stop_paying_for_it'),
        note: _said('stopping_holds_from_the_next_order'),
        action: _said('stop_paying_for_it'),
        onYes: () => _answer(offer, isAgreed: false),
      );

  Future<void> _answer(PlatformOfferModel offer,
      {required bool isAgreed}) async {
    _justAnswered = offer.key;
    _say(await _controller.answer(offer, isAgreed: isAgreed));
  }

  void _say(OfferOutcome outcome) {
    if (!mounted || (!outcome.isDone && outcome.words == null)) return;
    showCustomSnackBarWidget(
      _said(outcome.words ??
          'your_answer_is_saved_and_holds_from_the_next_order'),
      context,
      isError: !outcome.isDone,
      sanckBarType: outcome.isDone ? SnackBarType.success : SnackBarType.error,
    );
  }
}

/// What the yes of the shop comes to, drawn and in words, before it is given.
class _BeforeTheYes extends StatelessWidget {
  const _BeforeTheYes({required this.offer});

  final PlatformOfferModel offer;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double? ofEachHundred = offer.shopPaysOfEachHundredSold;

    return LavkooSheetWidget(
      title: getTranslated('agree_to_pay_this_part', context) ?? '',
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(getTranslated('cancel', context) ?? '')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(getTranslated('i_agree', context) ?? '')),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(PlatformOfferWords.nameOf(context, offer),
                style: LavkooType.words(17, FontWeight.w800, palette.text)
                    .copyWith(height: 1.4)),
            const SizedBox(height: 6),
            Text(
              <String>[
                PlatformOfferWords.shareOf(context, offer.shopPercent),
                if (ofEachHundred != null)
                  PlatformOfferWords.ofEachHundred(context, ofEachHundred),
                getTranslated('agreeing_holds_from_the_next_order', context) ??
                    '',
              ].join('\n'),
              style: LavkooType.note.copyWith(
                  fontSize: 14.5, height: 1.7, color: palette.secondText),
            ),
            if (offer.discountPercent case final double discount) ...<Widget>[
              const SizedBox(height: 16),
              HundredSoldWidget(
                  discountPercent: discount,
                  shopPercent: offer.shopPercent,
                  isShopPaying: true),
            ],
          ]),
    );
  }
}
