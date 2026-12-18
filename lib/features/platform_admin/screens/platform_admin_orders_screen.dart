import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_order_tile.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One market's orders, newest first: the list behind the counts on its card.
///
/// This answer is of ONE market and the server refuses every market with a 422,
/// so while every market is in view the screen asks for nothing and says which
/// choice it needs. The market is the market of the whole shell, chosen with the
/// same selector as on the overview.
///
/// The window is the window of the shell as well, chosen on the overview, as the
/// health screen takes it: the screen says which days it is showing rather than
/// offering a second place to change them.
///
/// Nothing here opens: this part of the API lists orders and answers nothing
/// about one, so the rows are to be read and not followed.
class PlatformAdminOrdersScreen extends StatelessWidget {
  const PlatformAdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final PlatformAdminFailure? failure = controller.ordersFailure;
        final bool hasList = controller.hasOrderList;

        return RefreshIndicator(
          onRefresh: () => controller.loadOrders(force: true),
          color: Theme.of(context).cardColor,
          backgroundColor: Theme.of(context).primaryColor,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            children: [
              PlatformMarketSelector(controller: controller, onChanged: () => controller.loadOrders()),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              if (failure != null && hasList) ...[
                PlatformAdminFailureBanner(failure: failure),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              ..._body(context, controller, failure, hasList),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _body(
      BuildContext context, PlatformAdminController controller, PlatformAdminFailure? failure, bool hasList) {
    if (controller.ordersNeedOneMarket) {
      return [
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Text(
            getTranslated('platform_admin_orders_one_market', context)!,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
          ),
        ),
      ];
    }

    if (!hasList && failure != null) {
      return [
        SizedBox(
          height: 320,
          child: PlatformAdminFailureView(
            failure: failure,
            onRetry: () => controller.loadOrders(force: true),
            onBackToAllMarkets: () {
              controller.selectMarket(PlatformMarketCode.all);
              controller.loadOrders();
            },
          ),
        ),
      ];
    }
    if (!hasList) return const [SizedBox(height: 320, child: PlatformAdminLoader())];

    return [
      _Provenance(window: controller.ordersWindow, generatedAt: controller.ordersGeneratedAt),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      if (controller.orders.isEmpty)
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Text(
            getTranslated('platform_admin_no_orders', context)!,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
          ),
        ),
      for (final PlatformOrderModel order in controller.orders)
        Padding(
          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          child: PlatformOrderTile(order: order),
        ),
      if (controller.ordersHaveMore)
        Center(
          child: controller.isLoadingMoreOrders
              ? const Padding(
                  padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton(
                  onPressed: controller.loadMoreOrders,
                  child: Text(getTranslated('platform_admin_load_more', context)!)),
        ),
      const SizedBox(height: Dimensions.paddingSizeLarge),
    ];
  }
}

/// Which days the list covers, and when it was worked out.
///
/// There is no live-or-saved word here as there is on the overview: this answer
/// carries no freshness of its own, so the screen says only what it was told.
class _Provenance extends StatelessWidget {
  final PlatformWindowModel? window;
  final DateTime? generatedAt;

  const _Provenance({required this.window, required this.generatedAt});

  @override
  Widget build(BuildContext context) {
    final PlatformWindowModel? window = this.window;
    final DateTime? generatedAt = this.generatedAt;
    final TextStyle style =
        robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (window != null) Text(PlatformAdminTexts.windowSummary(context, window), style: style),
      if (window != null && window.clamped) Text(getTranslated('platform_admin_window_cut', context)!, style: style),
      if (generatedAt != null)
        Text('${getTranslated('platform_admin_updated', context)!} ${PlatformAdminTexts.moment(generatedAt)}',
            style: style),
    ]);
  }
}
