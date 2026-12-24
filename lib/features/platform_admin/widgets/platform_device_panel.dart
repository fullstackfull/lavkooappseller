import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The phones of THIS session that the alerts are pushed to, and the way to add
/// or remove this one.
///
/// It sits on the alerts screen and not on the sessions screen because the part
/// of the API it belongs to is `alerts`: a device is only a way of receiving what
/// that endpoint already answers, and a grant with `alerts` and no `sessions`
/// must still be able to register a phone for the alerts it is entitled to.
///
/// The panel keeps its own confirmation and its own messages, as the sessions
/// screen keeps the ones for ending a session: it is the whole of the device
/// surface, and the alerts screen has one line of it. Its two writes are the
/// third and fourth things on this shell that are not a read.
///
/// **It never says which topics a phone should get.** The server names them from
/// the grant and the level, and what is drawn here is the list it sent back. A
/// phone cannot ask for a market its grant does not allow, nor for a topic of the
/// seller app, because it cannot ask at all.
class PlatformDevicePanel extends StatelessWidget {
  final PlatformAdminController controller;

  const PlatformDevicePanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final List<PlatformDeviceModel> devices = controller.devices;
    final PlatformAdminFailure? failure = controller.devicesFailure;
    final PlatformDeviceObstacle? obstacle = controller.deviceObstacle;

    // Nothing at all until the first answer: the alerts are what this screen is
    // for, and an empty box above them while a second call is on its way would
    // push them down for nothing.
    if (!controller.hasDevices && failure == null) {
      return const SizedBox.shrink();
    }

    // The gap above belongs to the panel and not to the screen that places it:
    // the screen cannot know whether anything will be drawn, and a gap over
    // nothing is dead space above the alerts.
    return Padding(
      padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      child: PlatformAdminPanel(
        child: PlatformAdminPanelHeading(
          title: getTranslated('platform_admin_devices', context)!,
          children: [
            if (failure != null) ...[
              PlatformAdminFailureBanner(failure: failure),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            ],
            if (devices.isEmpty)
              Text(
                getTranslated('platform_admin_devices_none', context)!,
                style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(context).hintColor),
              )
            else
              ...devices.map((PlatformDeviceModel device) => _Device(
                    device: device,
                    isThisPhone: controller.thisPhoneId == device.id,
                    isForgetting: controller.forgettingDeviceId == device.id,
                    onForget: controller.forgettingDeviceId == null &&
                            !controller.isRegisteringDevice
                        ? () => _confirmForget(context, device)
                        : null,
                  )),
            if (obstacle != null) ...[
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              PlatformAdminNote(
                text: PlatformAdminTexts.deviceObstacle(context, obstacle),
                icon: Icons.notifications_off_outlined,
              ),
            ],
            if (controller.canRegisterThisDevice) ...[
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: controller.isRegisteringDevice
                    ? const Padding(
                        padding:
                            EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                        child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : TextButton.icon(
                        onPressed: controller.forgettingDeviceId == null
                            ? () => _register(context)
                            : null,
                        icon: const Icon(Icons.notifications_active_outlined,
                            size: Dimensions.iconSizeDefault),
                        label: Text(
                            getTranslated(
                                'platform_admin_register_this_phone', context)!,
                            textAlign: TextAlign.start),
                      ),
              ),
            ],
            Text(
              getTranslated('platform_admin_devices_server_topics', context)!,
              style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeExtraSmall,
                  color: Theme.of(context).hintColor),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _register(BuildContext context) async {
    final PlatformAdminFailure? failure = await controller.registerThisDevice();
    if (!context.mounted) return;

    // An obstacle is not a failure and is already drawn in the panel: saying it
    // twice, once as a message that goes away, would read as something having
    // gone wrong with a call that was never made.
    if (failure != null) {
      showCustomSnackBarWidget(
          PlatformAdminTexts.failureTitle(context, failure), context);
      return;
    }
    if (controller.deviceObstacle != null) return;

    showCustomSnackBarWidget(
      getTranslated('platform_admin_device_registered', context),
      context,
      sanckBarType: SnackBarType.success,
    );
  }

  Future<void> _confirmForget(
      BuildContext context, PlatformDeviceModel device) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => CustomConfirmationDialogWidget(
        title: getTranslated('platform_admin_forget_device', dialogContext)!,
        description: getTranslated(
            'platform_admin_forget_device_question', dialogContext)!,
        yesButtonText: getTranslated('confirm', dialogContext)!,
        noButtonText: getTranslated('cancel', dialogContext)!,
        onYesPressed: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final PlatformAdminFailure? failure =
        await controller.forgetDevice(device.id);
    if (failure == null || !context.mounted) return;

    final bool alreadyGone =
        failure.kind == PlatformAdminFailureKind.deviceNotFound;
    showCustomSnackBarWidget(
      alreadyGone
          ? getTranslated('platform_admin_device_already_forgotten', context)
          : PlatformAdminTexts.failureTitle(context, failure),
      context,
      sanckBarType: alreadyGone ? SnackBarType.warning : SnackBarType.error,
    );
  }
}

/// One registered phone: what it is, what it was subscribed to, and the way to
/// stop it.
///
/// No push token, because the API answers none. The row is marked as this phone
/// only where this app run registered it -- see the controller's `thisPhoneId`,
/// which is the only honest way to know.
class _Device extends StatelessWidget {
  final PlatformDeviceModel device;
  final bool isThisPhone;
  final bool isForgetting;
  final VoidCallback? onForget;

  const _Device({
    required this.device,
    required this.isThisPhone,
    required this.isForgetting,
    required this.onForget,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime? registeredAt = device.registeredAt;

    return Padding(
      padding: const EdgeInsets.symmetric(
          vertical: Dimensions.paddingSizeExtraSmall),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Wrap(
                spacing: Dimensions.paddingSizeSmall,
                runSpacing: Dimensions.paddingSizeExtraSmall,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    PlatformAdminTexts.devicePlatform(context, device.platform),
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall),
                  ),
                  if (isThisPhone)
                    PlatformAdminTag(
                      label:
                          getTranslated('platform_admin_this_device', context)!,
                      color: Theme.of(context).primaryColor,
                    ),
                ]),
          ),
          if (isForgetting)
            const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
          else
            IconButton(
              onPressed: onForget,
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.notifications_off_outlined,
                  size: Dimensions.iconSizeDefault,
                  color: Theme.of(context).colorScheme.error,
                  semanticLabel:
                      getTranslated('platform_admin_forget_device', context)),
            ),
        ]),
        if (registeredAt != null)
          Text(
            '${getTranslated('platform_admin_device_registered_at', context)!}: ${PlatformAdminTexts.moment(registeredAt)}',
            style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeExtraSmall,
                color: Theme.of(context).hintColor),
          ),
        if (device.topics.isNotEmpty)
          Text(
            '${getTranslated('platform_admin_device_topics', context)!}: ${device.topics.join(', ')}',
            style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeExtraSmall,
                color: Theme.of(context).hintColor),
          ),
      ]),
    );
  }
}
