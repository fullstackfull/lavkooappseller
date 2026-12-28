import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_alert_tile.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_alert_work.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_device_panel.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_lantern.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_signpost_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) =>
            PlatformWatchedPage(
          controller: controller,
          load: controller.loadAlerts,
          isRead: controller.hasAlertList,
          failure: controller.alertsFailure,
          refusals: <PlatformAdminFailure>[
            if (controller.openAlertFailure != null)
              controller.openAlertFailure!,
            if (controller.acknowledgeFailure != null)
              controller.acknowledgeFailure!,
          ],
          above: <Widget>[
            PlatformLanternRow(
              chosen: controller.alertSeverity,
              onChosen: (String? severity) {
                controller.selectAlertSeverity(severity);
                controller.loadAlerts();
              },
            ),
            const SizedBox(height: 14),
          ],
          children: <Widget>[
            if (controller.alerts.isEmpty)
              PlatformAdminEmpty(
                  scene: LavkooScene.bell,
                  text: getTranslated('platform_admin_no_alerts', context)!)
            else
              ..._byWhatHasToBeDone(context, controller),
            if (controller.alertsHaveMore)
              PlatformMoreWidget(
                  isLoading: controller.isLoadingMoreAlerts,
                  onMore: controller.loadMoreAlerts),
            PlatformDevicePanel(controller: controller),
          ],
        ),
      );

  List<Widget> _byWhatHasToBeDone(
          BuildContext context, PlatformAdminController controller) =>
      <Widget>[
        for (final MapEntry<PlatformAlertWork, List<PlatformAlertModel>> work
            in PlatformAlertWork.among(controller.alerts).entries) ...<Widget>[
          _Work(work.key),
          for (final PlatformAlertModel alert in work.value)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _tile(context, controller, alert),
            ),
          const SizedBox(height: 12),
        ],
      ];

  Widget _tile(BuildContext context, PlatformAdminController controller,
          PlatformAlertModel alert) =>
      PlatformAlertTile(
        alert: alert,
        onOpen: controller.canOpen(alert)
            ? () => _open(context, controller, alert)
            : null,
        opensItsMarket: controller.opensItsMarket(alert),
        isOpening: controller.openingAlertId == alert.id,
        // Both the capability and the class, and nothing while another acknowledgement is
        // in flight: one at a time, so a double tap cannot record two (L2-3).
        onAcknowledge: controller.canAcknowledgeAlerts &&
                controller.acknowledgingAlertId == null
            ? () => _acknowledge(context, controller, alert)
            : null,
        isAcknowledging: controller.acknowledgingAlertId == alert.id,
      );

  /// Opens what one alert is about. Where it leads nowhere the banner above says why, from the controller's own failure.
  Future<void> _open(BuildContext context, PlatformAdminController controller,
      PlatformAlertModel alert) async {
    final List<PlatformDeepLink> ways = await controller.waysFrom(alert);
    if (!context.mounted || ways.isEmpty) return;

    final PlatformDeepLink? chosen = ways.length == 1
        ? ways.single
        : await PlatformSignpostSheet.show(context, ways);
    if (chosen != null) onOpen(chosen);
  }

  /// Records that this operator has seen one alert, and says so once the server has answered.
  ///
  /// The message says what did NOT happen as well as what did: the alert is still raised. A refusal
  /// is shown by the banner above, from the controller's own failure, as every other act of this
  /// shell shows one.
  Future<void> _acknowledge(BuildContext context,
      PlatformAdminController controller, PlatformAlertModel alert) async {
    final PlatformAdminFailure? failure = await withAFreshProof(context,
        controller, () => controller.acknowledgeAlert(alertId: alert.id));

    if (!context.mounted || failure != null) return;

    showCustomSnackBarWidget(
        getTranslated('platform_admin_alert_acknowledged', context), context,
        sanckBarType: SnackBarType.success);
  }
}

/// What has to be done about the alerts under it.
class _Work extends StatelessWidget {
  const _Work(this.work);

  final PlatformAlertWork work;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 10),
      child: Row(spacing: 9, children: <Widget>[
        Icon(work.icon, size: 19, color: palette.accent),
        Expanded(
          child: Text(work.name(context),
              style: LavkooType.label
                  .copyWith(height: 1.4, color: palette.secondText)),
        ),
      ]),
    );
  }
}
