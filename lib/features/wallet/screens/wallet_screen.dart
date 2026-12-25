import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_shimmer_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/screens/transaction_screen.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/wallet_transaction_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/chart_widget.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';

class WalletScreen extends StatefulWidget {
  final bool fromNotification;
  const WalletScreen({super.key, this.fromNotification = false});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {

  @override
  void initState() {
    if(widget.fromNotification && Provider.of<ProfileController>(context, listen: false).userInfoModel == null) {
      Provider.of<ProfileController>(context, listen: false).getSellerInfo();
    }
    final SellerAnalyticsController analytics = Provider.of<SellerAnalyticsController>(context, listen: false);
    if(analytics.userEarnings == null && !analytics.isEarningStatisticsLoading) {
      analytics.getDashboardRevenueData('yearEarn');
    }

    super.initState();
  }
  final ScrollController _scrollController = ScrollController();


  void _leave() {
    if(widget.fromNotification) {
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(
        builder: (BuildContext context) => const DashboardScreen(),
      ), (route) => false);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _refresh() async {
    Provider.of<TransactionController>(context, listen: false).getTransactionList(context,'all','','');
    Provider.of<ProfileController>(context, listen: false).getSellerInfo();
    int filterIndex = Provider.of<SellerAnalyticsController>(context, listen: false).revenueFilterTypeIndex;
    Provider.of<SellerAnalyticsController>(context, listen: false).getDashboardRevenueData(
      filterIndex == 0 ? 'yearEarn' : filterIndex == 1 ? 'MonthEarn' : 'WeekEarn');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if(widget.fromNotification || !didPop) _leave();
      },

      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CustomAppBarWidget(title: getTranslated('wallet', context), onBackPressed: _leave),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 4, bottom: 32),
            children: [
              Consumer<ProfileController>(
                builder: (context, seller, _) => seller.userInfoModel == null
                    ? const LavkooBonesWidget(height: 190, count: 2, padding: EdgeInsets.symmetric(horizontal: 16))
                    : Column(children: [
                        const WithdrawBalanceWidget().animateSectionEntrance(index: 0),
                        const SizedBox(height: 12),
                        _figures(context, seller).animateSectionEntrance(index: 1),
                      ]),
              ),

              LavkooSectionTitleWidget(
                title: getTranslated('withdraw_history', context)!,
                padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 6),
                onViewAll: ()=> Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const TransactionScreen())),
              ),
              Consumer<TransactionController>(builder: (context, transactions, _) => _history(context, transactions)),

              const ChartWidget().animateSectionEntrance(index: 2),
            ],
          ),
        ),
      ),
    );
  }

  /// Where the rest of the money went or waits.
  Widget _figures(BuildContext context, ProfileController seller) {
    final wallet = seller.userInfoModel!.wallet;
    LavkooFigure figure(String name, Object? amount, IconData icon) => LavkooFigure(
      name: '${getTranslated(name, context)}',
      value: PriceConverter.convertPrice(context, wallet == null ? 0.0 : double.parse(amount.toString())),
      icon: icon,
    );

    return LavkooFiguresWidget(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      figures: [
        figure('withdrawn', wallet?.withdrawn, Icons.north_east_rounded),
        figure('pending_withdrawn', wallet?.pendingWithdraw, Icons.hourglass_top_rounded),
        figure('commission_given', wallet?.commissionGiven, Icons.percent_rounded),
        figure('delivery_charge_earned', wallet?.deliveryChargeEarned, Icons.local_shipping_outlined),
        figure('collected_cash', wallet?.collectedCash, Icons.payments_outlined),
        figure('total_collected_tax', wallet?.totalTaxCollected, Icons.receipt_long_outlined),
      ],
    );
  }

  Widget _history(BuildContext context, TransactionController transactions) {
    final list = transactions.transactionList;
    if (list == null) {
      if (transactions.isLoading) return const TransactionShimmerWidget(count: 3);
      return Center(
        child: TextButton.icon(
          onPressed: () => transactions.getTransactionList(context, 'all', '', ''),
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: Text(getTranslated('show_the_history', context)!),
        ),
      );
    }
    if (list.isEmpty) {
      return LavkooCardWidget(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          Icon(Icons.receipt_long_outlined, color: LavkooPalette.of(context).mutedText),
          const SizedBox(width: 12),
          Expanded(child: Text(getTranslated('withdrawals_will_stand_here', context)!,
            style: robotoRegular.copyWith(fontSize: 13.5, height: 1.5, color: LavkooPalette.of(context).mutedText),
          )),
        ]),
      );
    }

    return WalletTransactionListViewWidget(transactionProvider: transactions, limit: 5);
  }
}
