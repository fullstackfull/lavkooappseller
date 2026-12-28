import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/earnings_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/screens/transaction_screen.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_shimmer_widget.dart';
import 'package:syriacosmeticsmanger/features/wallet/controllers/wallet_controller.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/rest_of_the_money_widget.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/wallet_transaction_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/helper/leave_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The shop's money: the card with what can be taken out, the button for it under the thumb, what became
/// of every request, where the rest of the money is, and what came in over the year.
class WalletScreen extends StatefulWidget {
  final bool fromNotification;
  const WalletScreen({super.key, this.fromNotification = false});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  static const int _requestsHere = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _readWhatIsMissing();
    });
  }

  void _readWhatIsMissing() {
    final ProfileController profile =
        Provider.of<ProfileController>(context, listen: false);
    if (widget.fromNotification && profile.userInfoModel == null) {
      profile.getSellerInfo();
    }
    Provider.of<WalletController>(context, listen: false)
        .getWithdrawMethods(context);

    final SellerAnalyticsController analytics =
        Provider.of<SellerAnalyticsController>(context, listen: false);
    if (analytics.userEarnings == null &&
        !analytics.isEarningStatisticsLoading) {
      analytics.getDashboardRevenueData('yearEarn');
    }
    _readRequests();
  }

  Future<void> _readRequests() =>
      Provider.of<TransactionController>(context, listen: false)
          .getTransactionList(context, 'all', '', '');

  Future<void> _refresh() async {
    _readRequests();
    Provider.of<ProfileController>(context, listen: false).getSellerInfo();
    final SellerAnalyticsController analytics =
        Provider.of<SellerAnalyticsController>(context, listen: false);
    analytics.getDashboardRevenueData(switch (
        analytics.revenueFilterTypeIndex) {
      0 => 'yearEarn',
      1 => 'MonthEarn',
      _ => 'WeekEarn'
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) leavePage(context, home: const DashboardScreen());
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('wallet', context),
            onBackPressed: () =>
                leavePage(context, home: const DashboardScreen())),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: Consumer<ProfileController>(
            builder: (BuildContext context, ProfileController profile, _) =>
                ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 6, bottom: 32),
              children: <Widget>[
                ..._money(context, profile.userInfoModel),
                const SizedBox(height: 12),
                const EarningsWidget(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
          FilledButton.icon(
            onPressed: () => askForAWithdrawal(context),
            icon: const Icon(Icons.north_east_rounded, size: 19),
            label: Text(getTranslated('withdraw', context)!),
          ),
        ]),
      ),
    );
  }

  List<Widget> _money(BuildContext context, ProfileInfoModel? seller) {
    final Wallet? wallet = seller?.wallet;

    return <Widget>[
      if (seller == null)
        const LavkooBonesWidget(
            of: LavkooBones.stage,
            height: 210,
            padding: EdgeInsets.symmetric(horizontal: 16))
      else
        WithdrawBalanceWidget(
            wallet: wallet,
            owner: <String?>[seller.fName, seller.lName]
                .whereType<String>()
                .join(' ')),
      LavkooSectionTitleWidget(
        title: getTranslated('withdraw_history', context)!,
        note: getTranslated('newest_first', context),
        onViewAll: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (BuildContext context) => const TransactionScreen())),
      ),
      Consumer<TransactionController>(
          builder: (BuildContext context, TransactionController requests, _) =>
              _requests(context, requests)),
      if (wallet != null) ...<Widget>[
        LavkooSectionTitleWidget(
          title: getTranslated('the_rest_of_your_money', context)!,
          note: getTranslated('the_rest_of_your_money_note', context),
        ),
        RestOfTheMoneyWidget(wallet: wallet),
      ],
    ];
  }

  Widget _requests(BuildContext context, TransactionController requests) {
    final List<TransactionModel>? all = requests.transactionList;
    if (all == null) {
      return LavkooUnreadWidget.line(
        why: requests.whyNotRead(),
        again: _readRequests,
        waiting: const TransactionShimmerWidget(count: 2),
      );
    }
    if (all.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.card,
        sceneSize: 112,
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 8),
        title: getTranslated('no_withdrawals_yet', context)!,
        note: getTranslated('withdrawals_will_stand_here', context),
      );
    }

    return WalletTransactionListViewWidget(
        transactionProvider: requests, limit: _requestsHere);
  }
}
