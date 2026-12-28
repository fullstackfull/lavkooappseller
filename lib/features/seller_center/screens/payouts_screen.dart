import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_account_model.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/money_flacon_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/payout_cheque_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/request_payout_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
    return Consumer<SellerCenterController>(builder: (BuildContext context, SellerCenterController sellerCenter, _) {
      final PayoutOverviewModel? payouts = sellerCenter.payouts;

      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('payouts', context)),
        bottomNavigationBar: payouts == null
            ? null
            : LavkooBottomBarWidget(children: <Widget>[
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
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            children: payouts == null
                ? <Widget>[
                    LavkooUnreadWidget(
                      why: sellerCenter.whyNotRead('payouts'),
                      again: sellerCenter.getPayouts,
                      waiting: const Column(children: <Widget>[
                        LavkooBonesWidget(of: LavkooBones.stage, height: 230),
                        SizedBox(height: 28),
                        LavkooBonesWidget(height: 150, count: 2),
                      ]),
                    ),
                  ]
                : _parts(context, payouts),
          ),
        ),
      );
    });
  }

  List<Widget> _parts(BuildContext context, PayoutOverviewModel payouts) {
    return <Widget>[
      _WithdrawableStage(payouts: payouts),
      // A refusal the seller can act on beats a disabled button with no reason.
      if (!payouts.choosesAnAccount)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: _reasons(context, !payouts.payoutEligible, payouts.inCoolingPeriod)),
        ),
      if (payouts.choosesAnAccount)
        for (final PayoutAccountModel account in payouts.accounts)
          _AccountWidget(
            account: account,
            reasons: _reasons(context, !payouts.isEligible(account), payouts.isHeldUp(account)),
          ),
      LavkooSectionTitleWidget(
        title: getTranslated('where_your_money_stands', context)!,
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
      ),
      ..._ledgers(context, payouts),
      LavkooSectionTitleWidget(
        title: getTranslated('payout_history', context)!,
        note: payouts.requests.length > 1 ? getTranslated('newest_first', context) : null,
        padding: const EdgeInsets.fromLTRB(20, 34, 20, 14),
      ),
      if (payouts.requests.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.card,
          title: getTranslated('no_payout_request_yet', context)!,
          note: getTranslated('no_payout_request_yet_note', context),
        ),
      for (final PayoutRequestModel request in payouts.requests)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: PayoutChequeWidget(
            request: request,
            amount: _amountOf(context, request, payouts),
            onCancel: request.isOpen && request.id != null
                ? () => Provider.of<SellerCenterController>(context, listen: false).cancelPayout(request.id!)
                : null,
          ),
        ),
    ];
  }

  /// Where the shop is owed several currencies, each request is written in the one it was made in.
  String _amountOf(BuildContext context, PayoutRequestModel request, PayoutOverviewModel payouts) {
    final String currency = request.currency ?? '';

    return payouts.choosesAnAccount && currency.isNotEmpty
        ? MarketMoney.forCurrency(currency).amountWithCurrency(request.amount, markOnRight: true)
        : PriceConverter.convertPrice(context, request.amount);
  }

  /// Every bucket the ledger reports. What is held for a request and what was paid out arrive as sums taken off, with a
  /// minus; their names say that already, so they are written without it.
  ///
  /// Two currencies have no combined buckets, so each currency's own are shown. A figure in a currency that
  /// is named is written as it came rather than converted: these are different kinds of money. The refusal
  /// is never printed as 0.00, because a zero is a figure a seller acts on (K-04.2).
  List<Widget> _ledgers(BuildContext context, PayoutOverviewModel payouts) {
    if (!payouts.totalsRefused) {
      return <Widget>[
        _ledger(null, <String, double?>{
          'available': payouts.available,
          'pending': payouts.pending,
          'on_hold': payouts.reserved?.abs(),
          'already_paid_out': payouts.paid?.abs(),
          'total_balance': payouts.balance,
        }, (double amount) => PriceConverter.convertPrice(context, amount)),
      ];
    }

    return <Widget>[
      for (final CurrencyFiguresModel group in payouts.balancesByCurrency)
        _ledger(group.currencyCode, <String, double?>{
          'available': group['available'],
          'pending': group['pending'],
          'on_hold': group['reserved']?.abs(),
          'already_paid_out': group['paid']?.abs(),
          'total_balance': group['balance'],
        }, (double amount) => PriceConverter.amountOfCurrency(context, amount, group.currencyCode)),
    ];
  }

  Widget _ledger(String? currency, Map<String, double?> buckets, String Function(double amount) written) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        if (currency != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(currency, style: LavkooType.title.copyWith(color: LavkooPalette.of(context).accent)),
          ),
        MoneyFlaconWidget(buckets: buckets, written: written),
      ]),
    );
  }

  /// What stands between the seller and a payout.
  List<Widget> _reasons(BuildContext context, bool isUnverified, bool isHeldUp) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return <Widget>[
      if (isUnverified)
        LavkooNoticeWidget(
          icon: Icons.verified_user_outlined,
          color: palette.warning,
          margin: const EdgeInsets.only(top: 12),
          child: Text(getTranslated('kyc_verification_required', context)!),
        ),
      if (isHeldUp)
        LavkooNoticeWidget(
          icon: Icons.schedule_rounded,
          color: palette.warning,
          margin: const EdgeInsets.only(top: 12),
          child: Text(getTranslated('bank_details_recently_changed', context)!),
        ),
    ];
  }
}

/// What may be asked for now. Two currencies and there is no one ceiling, so the reason the server gave stands
/// where the figure would have been: a zero looks authoritative in a way a sentence does not (K-04.2).
class _WithdrawableStage extends StatelessWidget {
  const _WithdrawableStage({required this.payouts});

  final PayoutOverviewModel payouts;

  @override
  Widget build(BuildContext context) {
    return LavkooStageWidget(
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          LavkooStageNameWidget(getTranslated('withdrawable_balance', context)!, buttons: 0),
          const SizedBox(height: 12),
          if (payouts.totalsRefused)
            Text(getTranslated(payouts.totalsRefusedBecause!, context) ?? payouts.totalsRefusedBecause!,
                style: LavkooType.title.copyWith(height: 1.5, color: palette.text))
          else
            // The figure is a ceiling, so it is cut and not rounded: rounding up would advertise more than
            // the ledger allows.
            LavkooCountWidget(PriceConverter.convertPriceForWithdraw(context, payouts.withdrawable ?? 0),
                markColor: palette.accent),
          if ((payouts.withdrawable ?? 0) < 0 && !payouts.totalsRefused) const _BelowZero(),
        ]);
      }),
    );
  }
}

/// Why there can be less than nothing to withdraw, and what becomes of it.
class _BelowZero extends StatelessWidget {
  const _BelowZero();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(getTranslated('withdrawable_below_zero', context)!,
            style: LavkooType.note.copyWith(height: 1.55, color: LavkooPalette.of(context).secondText)),
      );
}

/// One balance of a shop that has several: what may be asked from it, and what stands in the way.
class _AccountWidget extends StatelessWidget {
  const _AccountWidget({required this.account, required this.reasons});

  final PayoutAccountModel account;
  final List<Widget> reasons;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = account.nameIn(context);

    return LavkooPaneWidget(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(name.isEmpty ? account.currency : name, style: LavkooType.title.copyWith(color: palette.text)),
        const SizedBox(height: 8),
        LavkooFairLineWidget(
          words: Text(getTranslated('withdrawable_balance', context)!,
              style: LavkooType.note.copyWith(color: palette.mutedText)),
          figure: LavkooFigureText(account.ceilingWithCurrency,
              size: 27, color: palette.text, markColor: palette.accent),
        ),
        if (account.withdrawable < 0) const _BelowZero(),
        ...reasons,
      ]),
    );
  }
}
