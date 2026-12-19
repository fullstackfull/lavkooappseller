import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_report_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// ONE market's summary over the window the shell is showing.
///
/// The third drill-down with no rows, and the first of those that HAS a window:
/// its figures are of the days the overview's chip names, so the window is passed
/// to the drill-down and said above the panels, as it is over a list of orders.
/// Saying which days a money figure covers is not decoration -- a total of
/// thirty days under a chip reading seven would be a figure that lies about its
/// own dates.
class PlatformAdminReportScreen extends StatelessWidget {
  const PlatformAdminReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final PlatformReportState? report = controller.report;

        return PlatformAdminMarketDrilldown(
          controller: controller,
          failure: controller.reportFailure,
          hasList: controller.hasReport,
          needOneMarket: controller.reportNeedOneMarket,
          onLoad: controller.loadReport,
          window: report?.window,
          generatedAt: report?.generatedAt,
          header: report == null ? null : PlatformReportCard(report: report),
          chooseOneMarket:
              getTranslated('platform_admin_report_one_market', context)!,
          // No `nothingHere` and no rows: a summary of a market that sold
          // nothing is still a complete summary, and each of its blocks says
          // for itself whether it has figures or a reason.
          rows: const <Widget>[],
        );
      },
    );
  }
}
