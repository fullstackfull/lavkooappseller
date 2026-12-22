import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_alert_tile.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_device_panel.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What the platform has noticed in the markets the admin may see, worst first.
///
/// The market is the market of the whole shell, chosen with the same selector as
/// on the overview. An alert opens what it is about: the one order, product or shop
/// behind it, the list of the several, or its market where the grant includes
/// neither. An alert about more than one kind of thing asks which is wanted.
///
/// The phones these alerts are pushed to are here too, in one panel: a device is
/// only a way of receiving what this endpoint answers, and it is this part of the
/// API -- `alerts` -- that a grant must include for either. The panel draws
/// nothing at all until its own answer has arrived, so the alerts are never held
/// up or pushed down by it.
class PlatformAdminAlertsScreen extends StatelessWidget {
  /// Opens the screen an alert leads to: a list, or the one that shows the market's card.
  final ValueChanged<PlatformDeepLink> onOpen;

  const PlatformAdminAlertsScreen({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final PlatformAdminFailure? failure = controller.alertsFailure;
        final bool hasList = controller.hasAlertList;

        return RefreshIndicator(
          onRefresh: () => controller.loadAlerts(force: true),
          color: Theme.of(context).cardColor,
          backgroundColor: Theme.of(context).primaryColor,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            children: [
              PlatformMarketSelector(controller: controller, onChanged: () => controller.loadAlerts()),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              PlatformChipRow<String?>(
                selected: controller.alertSeverity,
                options: [
                  PlatformChipOption<String?>(
                      value: null, label: getTranslated('platform_admin_severity_all', context)!),
                  for (final String severity in PlatformSeverity.all)
                    PlatformChipOption<String?>(value: severity, label: PlatformAdminTexts.severity(context, severity)),
                ],
                onSelected: (String? severity) {
                  controller.selectAlertSeverity(severity);
                  controller.loadAlerts();
                },
              ),
              PlatformDevicePanel(controller: controller),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              for (final PlatformAdminFailure refusal in <PlatformAdminFailure>[
                if (failure != null && hasList) failure,
                if (controller.openAlertFailure != null) controller.openAlertFailure!,
                if (controller.acknowledgeFailure != null) controller.acknowledgeFailure!,
              ]) ...[
                PlatformAdminFailureBanner(failure: refusal),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              ..._body(context, controller, failure, hasList),
            ],
          ),
        );
      },
    );
  }

  /// Opens what one alert is about. Where it leads nowhere the banner above says why, from the controller's own failure.
  Future<void> _open(BuildContext context, PlatformAdminController controller, PlatformAlertModel alert) async {
    final List<PlatformDeepLink> ways = await controller.waysFrom(alert);
    if (!context.mounted || ways.isEmpty) return;

    final PlatformDeepLink? chosen = ways.length == 1 ? ways.single : await _choose(context, ways);
    if (chosen != null) onOpen(chosen);
  }

  Future<PlatformDeepLink?> _choose(BuildContext context, List<PlatformDeepLink> ways) => showDialog<PlatformDeepLink>(
        context: context,
        builder: (BuildContext dialogContext) => SimpleDialog(
          title: Text(getTranslated('platform_admin_choose_what_to_open', dialogContext)!),
          children: <Widget>[
            for (final PlatformDeepLink way in ways)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, way),
                child: Text(
                  way.narrowing.id == null
                      ? PlatformAdminTexts.place(dialogContext, way.place)
                      : '${PlatformAdminTexts.place(dialogContext, way.place)} #${way.narrowing.id}',
                ),
              ),
          ],
        ),
      );

  /// Records that this operator has seen one alert, and says so once the server has answered.
  ///
  /// The message says what did NOT happen as well as what did: the alert is still raised. A refusal
  /// is shown by the banner above, from the controller's own failure, as every other act of this
  /// shell shows one.
  Future<void> _acknowledge(
      BuildContext context, PlatformAdminController controller, PlatformAlertModel alert) async {
    final PlatformAdminFailure? failure = await controller.acknowledgeAlert(alertId: alert.id);

    if (!context.mounted || failure != null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(getTranslated('platform_admin_alert_acknowledged', context)!)),
    );
  }

  List<Widget> _body(
      BuildContext context, PlatformAdminController controller, PlatformAdminFailure? failure, bool hasList) {
    if (!hasList && failure != null) {
      return [
        SizedBox(
          height: 320,
          child: PlatformAdminFailureView(
            failure: failure,
            onRetry: () => controller.loadAlerts(force: true),
            onBackToAllMarkets: () {
              controller.selectMarket(PlatformMarketCode.all);
              controller.loadAlerts();
            },
          ),
        ),
      ];
    }
    if (!hasList) return const [SizedBox(height: 320, child: PlatformAdminLoader())];

    if (controller.alerts.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Text(
            getTranslated('platform_admin_no_alerts', context)!,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
          ),
        ),
      ];
    }

    return [
      for (final PlatformAlertModel alert in controller.alerts)
        Padding(
          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          child: PlatformAlertTile(
            alert: alert,
            onOpen: controller.canOpen(alert) ? () => _open(context, controller, alert) : null,
            opensItsMarket: controller.opensItsMarket(alert),
            isOpening: controller.openingAlertId == alert.id,
            // Both the capability and the class, and nothing while another acknowledgement is
            // in flight: one at a time, so a double tap cannot record two (L2-3).
            onAcknowledge: controller.canAcknowledgeAlerts && controller.acknowledgingAlertId == null
                ? () => _acknowledge(context, controller, alert)
                : null,
            isAcknowledging: controller.acknowledgingAlertId == alert.id,
          ),
        ),
      if (controller.alertsHaveMore)
        Center(
          child: controller.isLoadingMoreAlerts
              ? const Padding(
                  padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: CircularProgressIndicator(strokeWidth: 2))
              : TextButton(
                  onPressed: controller.loadMoreAlerts,
                  child: Text(getTranslated('platform_admin_load_more', context)!)),
        ),
      const SizedBox(height: Dimensions.paddingSizeLarge),
    ];
  }
}
