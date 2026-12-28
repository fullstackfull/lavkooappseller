import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_return_tile.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One market's refund requests, newest first: the list behind the returns
/// figures on its card.
///
/// It is the orders screen with other rows, deliberately: one market at a time,
/// the shell's own window, a page at a time, and the same sentences while each of
/// those is missing, all of it [PlatformAdminMarketDrilldown].
class PlatformAdminReturnsScreen extends StatelessWidget {
  const PlatformAdminReturnsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        return PlatformAdminMarketDrilldown(
          controller: controller,
          place: PlatformAlertPlace.returns,
          failure: controller.returnsFailure,
          hasList: controller.hasReturnList,
          needOneMarket: controller.returnsNeedOneMarket,
          onLoad: controller.loadReturns,
          onLoadMore: controller.loadMoreReturns,
          haveMore: controller.returnsHaveMore,
          loadingMore: controller.isLoadingMoreReturns,
          window: controller.returnsWindow,
          generatedAt: controller.returnsGeneratedAt,
          chooseOneMarket:
              getTranslated('platform_admin_returns_one_market', context)!,
          nothingHere: getTranslated('platform_admin_no_returns', context)!,
          emptyScene: LavkooScene.parcel,
          rows: <Widget>[
            for (final PlatformReturnModel request in controller.returns)
              Padding(
                padding:
                    const EdgeInsets.only(bottom: 12),
                child: PlatformReturnTile(request: request),
              ),
          ],
        );
      },
    );
  }
}
