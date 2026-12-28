import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_dialog_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_account_model.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/request_payout_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/status_pill_widget.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Ledger payouts: what is available, pending and reserved, what can actually
/// be withdrawn right now, and the history of requests with their state.
class PayoutsScreen extends StatefulWidget {
  const PayoutsScreen({super.key});

  @override
  State<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends State<PayoutsScreen> {
  @override
  void initState() {
    Provider.of<SellerCenterController>(context, listen: false).getPayouts();
    super.initState();
  }

  /// A refusal is not a ceiling of zero and not an unlimited one: there is no ceiling, so there is nothing to
  /// ask against. `hasWithdrawableFigure` is named as well as the figure itself, so a server that ever
  /// answered both a figure and a refusal refuses the request rather than letting the figure win (K-04.2).
  bool _canRequest(PayoutOverviewModel payouts) {
    final bool canRequest = payouts.hasWithdrawableFigure &&
        payouts.withdrawable! > 0 &&
        payouts.payoutEligible &&
        !payouts.inCoolingPeriod;

    return payouts.choosesAnAccount ? payouts.askableAccounts.isNotEmpty : canRequest;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SellerCenterController>(builder: (context, sellerCenter, _) {
      final PayoutOverviewModel? payouts = sellerCenter.payouts;

      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('payouts', context)),
        bottomNavigationBar: payouts == null
            ? null
            : LavkooBottomBarWidget(children: [
                ElevatedButton(
                  onPressed: !_canRequest(payouts)
                      ? null
                      : () => showLavkooSheet<void>(context, (_) => RequestPayoutSheetWidget(payouts: payouts)),
                  child: Text(getTranslated('request_payout', context)!),
                ),
              ]),
        body: RefreshIndicator(
          onRefresh: () => Provider.of<SellerCenterController>(context, listen: false).getPayouts(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: payouts == null
                ? [LavkooUnreadWidget(
                    why: sellerCenter.whyNotRead('payouts'),
                    again: sellerCenter.getPayouts,
                    waiting: const LavkooBonesWidget(height: 112, count: 5, padding: EdgeInsets.zero),
                  )]
                : _parts(context, payouts),
          ),
        ),
      );
    });
  }

  List<Widget> _parts(BuildContext context, PayoutOverviewModel payouts) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return [
      _WithdrawableWidget(payouts: payouts).animateSectionEntrance(index: 0),
      // A refusal the seller can act on beats a disabled button with no reason.
      if (!payouts.choosesAnAccount) ..._reasons(context, !payouts.payoutEligible, payouts.inCoolingPeriod),
      if (payouts.choosesAnAccount)
        for (final PayoutAccountModel account in payouts.accounts)
          _AccountCardWidget(
            account: account,
            reasons: _reasons(context, !payouts.isEligible(account), payouts.isHeldUp(account)),
          ),
      // Every bucket the ledger reports, including the ones it returns as negatives (money held for a request,
      // money already paid out): they sum to the total, so none can be left out.
      //
      // Two currencies and there are no combined buckets to show, so each currency's own are listed instead.
      // The screen must never print the refusal as 0.00: a zero is a figure a seller acts on (K-04.2).
      if (payouts.totalsRefused)
        for (final CurrencyFiguresModel group in payouts.balancesByCurrency)
          _buckets(context, group.currencyCode, <String, double?>{
            'available': group['available'],
            'pending': group['pending'],
            'on_hold': group['reserved'],
            'already_paid_out': group['paid'],
            'total_balance': group['balance'],
          }, currencyCode: group.currencyCode)
      else
        _buckets(context, getTranslated('where_your_money_stands', context)!, <String, double?>{
          'available': payouts.available,
          'pending': payouts.pending,
          'on_hold': payouts.reserved,
          'already_paid_out': payouts.paid,
          'total_balance': payouts.balance,
        }).animateSectionEntrance(index: 1),
      if (payouts.requests.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.card,
          title: getTranslated('no_payout_request_yet', context)!,
          note: getTranslated('no_payout_request_yet_note', context),
        )
      else ...[
        LavkooSectionTitleWidget(
          title: getTranslated('payout_history', context)!,
          padding: const EdgeInsetsDirectional.only(start: 4, top: 8, bottom: 10),
        ),
        LavkooCardWidget(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(children: [
            for (final (int index, PayoutRequestModel request) in payouts.requests.indexed) ...[
              if (index > 0) Divider(height: 1, indent: 16, endIndent: 16, color: palette.border),
              _PayoutRequestWidget(request: request, inOwnCurrency: payouts.choosesAnAccount),
            ],
          ]),
        ).animateSectionEntrance(index: 2),
      ],
    ];
  }

  /// What stands between the seller and a payout.
  List<Widget> _reasons(BuildContext context, bool isUnverified, bool isHeldUp) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return [
      if (isUnverified)
        LavkooNoticeWidget(
          icon: Icons.verified_user_outlined,
          color: palette.warning,
          child: Text(getTranslated('kyc_verification_required', context)!),
        ),
      if (isHeldUp)
        LavkooNoticeWidget(
          icon: Icons.schedule_rounded,
          color: palette.error,
          child: Text(getTranslated('bank_details_recently_changed', context)!),
        ),
    ];
  }

  /// The buckets of one ledger, the last of them their sum.
  ///
  /// A figure in a currency the card names is written as it came rather than converted to the display currency:
  /// these are different kinds of money. A figure the server refused to produce is a dash, never a zero.
  Widget _buckets(BuildContext context, String title, Map<String, double?> buckets, {String? currencyCode}) {
    return LavkooGroupWidget(
      title: title,
      child: Column(children: [
        for (final MapEntry<String, double?> bucket in buckets.entries) ...[
          if (bucket.key == 'total_balance') const Divider(height: 18),
          LavkooFactWidget(
            name: getTranslated(bucket.key, context)!,
            value: _figure(context, bucket.value, currencyCode),
            isStrong: bucket.key == 'total_balance',
          ),
        ],
      ]),
    );
  }

  /// Kept from left to right, or the minus of a held amount lands on its wrong side in Arabic.
  String _figure(BuildContext context, double? amount, String? currencyCode) {
    if (amount == null) return '—';
    final String figure = currencyCode == null
        ? PriceConverter.convertPrice(context, amount)
        : PriceConverter.amountOfCurrency(context, amount, currencyCode);

    return amount < 0 ? '\u2066$figure\u2069' : figure;
  }
}

/// What may be asked for now. Two currencies and there is no one ceiling, so the reason the server gave stands
/// where the figure would have been: a zero looks authoritative in a way a sentence does not (K-04.2).
class _WithdrawableWidget extends StatelessWidget {
  final PayoutOverviewModel payouts;
  const _WithdrawableWidget({required this.payouts});

  @override
  Widget build(BuildContext context) {
    return LavkooNightPanelWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: !payouts.totalsRefused
          // The withdrawable figure is a ceiling, so it truncates rather than rounds: rounding up would
          // advertise more than the ledger allows.
          ? LavkooMainFigureWidget(
              name: getTranslated('withdrawable_balance', context)!,
              value: PriceConverter.convertPriceForWithdraw(context, payouts.withdrawable ?? 0),
            )
          : Builder(builder: (BuildContext context) {
              final LavkooPalette palette = LavkooPalette.of(context);

              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(getTranslated('withdrawable_balance', context)!,
                    style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText)),
                const SizedBox(height: 6),
                Text(getTranslated(payouts.totalsRefusedBecause!, context) ?? payouts.totalsRefusedBecause!,
                    style: robotoMedium.copyWith(fontSize: 16, height: 1.5, color: palette.text)),
              ]);
            }),
    );
  }
}

/// One balance of a shop that has several: what may be asked from it, and what stands in the way.
class _AccountCardWidget extends StatelessWidget {
  final PayoutAccountModel account;
  final List<Widget> reasons;
  const _AccountCardWidget({required this.account, required this.reasons});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = account.nameIn(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name.isEmpty ? account.currency : name,
            style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
        const SizedBox(height: 6),
        Text(getTranslated('withdrawable_balance', context)!,
            style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
        Text(account.ceilingWithCurrency, style: robotoBold.copyWith(fontSize: 22, color: palette.primary)),
        if (reasons.isNotEmpty) const SizedBox(height: 12),
        ...reasons,
      ]),
    );
  }
}

class _PayoutRequestWidget extends StatelessWidget {
  final PayoutRequestModel request;

  /// Whether the shop is owed several currencies, so that each request is written in the one it was made in.
  final bool inOwnCurrency;
  const _PayoutRequestWidget({required this.request, this.inOwnCurrency = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
                inOwnCurrency && (request.currency ?? '').isNotEmpty
                    ? MarketMoney.forCurrency(request.currency!).amountWithCurrency(request.amount, markOnRight: true)
                    : PriceConverter.convertPrice(context, request.amount),
                style: robotoBold.copyWith(fontSize: 17, color: palette.text)),
          ),
          StatusPillWidget(status: request.status),
        ]),
        const SizedBox(height: 2),
        Row(children: [
          Expanded(
            child: Text(
                [if (request.reference != null) '\u2068${request.reference}\u2069', if (request.createdAt != null) DayNames.day(context, request.createdAt)]
                    .join(' · '),
                style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
          ),
          if (request.isOpen && request.id != null)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: palette.error),
              onPressed: () => showAnimatedDialogWidget(
                context,
                ConfirmationDialogWidget(
                  icon: Images.accountDeleteWarning,
                  title: getTranslated('cancel_payout_request', context),
                  description: getTranslated('cancel_payout_request_confirmation', context),
                  onYesPressed: () {
                    Navigator.pop(context);
                    Provider.of<SellerCenterController>(context, listen: false).cancelPayout(request.id!);
                  },
                ),
                isFlip: true,
              ),
              child: Text(getTranslated('cancel_request', context)!),
            ),
        ]),
      ]),
    );
  }
}
