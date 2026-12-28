import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
    final PlatformAdminFailure? failure = controller.devicesFailure;

    // Nothing at all until the first answer: the alerts are what this screen is for.
    if (!controller.hasDevices && failure == null) {
      return const SizedBox.shrink();
    }

    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(getTranslated('platform_admin_devices', context)!,
                style: LavkooType.title
                    .copyWith(height: 1.4, color: palette.text)),
            const SizedBox(height: 2),
            Text(
                getTranslated('platform_admin_devices_server_topics', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.mutedText)),
            const SizedBox(height: 14),
            if (failure != null) ...<Widget>[
              PlatformAdminFailureBanner(failure: failure),
              const SizedBox(height: 12),
            ],
            ..._phones(context, palette),
            if (controller.deviceObstacle != null)
              PlatformAdminNote(
                text: PlatformAdminTexts.deviceObstacle(
                    context, controller.deviceObstacle!),
                icon: Icons.notifications_off_outlined,
              ),
            if (controller.canRegisterThisDevice) _tellThisPhone(context),
          ]),
    );
  }

  List<Widget> _phones(BuildContext context, LavkooPalette palette) {
    if (controller.devices.isEmpty) {
      return <Widget>[
        Row(spacing: 16, children: <Widget>[
          const _Phone(isReached: false),
          Expanded(
            child: Text(getTranslated('platform_admin_devices_none', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.55, color: palette.secondText)),
          ),
        ]),
        const SizedBox(height: 14),
      ];
    }

    return <Widget>[
      for (final PlatformDeviceModel device in controller.devices) ...<Widget>[
        _Device(
          device: device,
          isThisPhone: controller.thisPhoneId == device.id,
          isForgetting: controller.forgettingDeviceId == device.id,
          onForget: controller.forgettingDeviceId == null &&
                  !controller.isRegisteringDevice
              ? () => _confirmForget(context, device)
              : null,
        ),
        const SizedBox(height: 14),
      ],
    ];
  }

  Widget _tellThisPhone(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: controller.isRegisteringDevice
            ? const SizedBox.square(
                dimension: 44,
                child: Center(child: LavkooBusyMarkWidget(size: 22)))
            : TextButton.icon(
                style: platformActionStyle(context),
                onPressed: controller.forgettingDeviceId == null
                    ? () => _register(context)
                    : null,
                icon: const Icon(Icons.notifications_active_outlined, size: 20),
                label: Text(
                    getTranslated(
                        'platform_admin_register_this_phone', context)!,
                    textAlign: TextAlign.start),
              ),
      );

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
    final bool isMeant = await askThePlatformOperator(
      context,
      title: getTranslated('platform_admin_forget_device', context)!,
      question: getTranslated('platform_admin_forget_device_question', context)!,
      isGrave: true,
    );
    if (!isMeant || !context.mounted) return;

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
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Phone(isReached: true, isThisOne: isThisPhone),
          const SizedBox(width: 16),
          Expanded(child: _words(context)),
          SizedBox.square(
            dimension: 44,
            child: isForgetting
                ? const Center(child: LavkooBusyMarkWidget(size: 20))
                : IconButton(
                    onPressed: onForget,
                    icon: Icon(Icons.notifications_off_outlined,
                        size: 20,
                        color: LavkooPalette.of(context).error,
                        semanticLabel: getTranslated(
                            'platform_admin_forget_device', context)),
                  ),
          ),
        ],
      );

  Widget _words(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? registeredAt = device.registeredAt;
    final TextStyle about =
        LavkooType.note.copyWith(height: 1.5, color: palette.secondText);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
              spacing: 9,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                    PlatformAdminTexts.devicePlatform(context, device.platform),
                    style: LavkooType.words(16, FontWeight.w800, palette.text)
                        .copyWith(height: 1.4)),
                if (isThisPhone)
                  PlatformAdminTag(
                      label:
                          getTranslated('platform_admin_this_device', context)!,
                      color: palette.success),
              ]),
          if (registeredAt != null)
            Text(
                '${getTranslated('platform_admin_device_registered_at', context)!}: ${PlatformAdminTexts.moment(registeredAt)}',
                style: about),
          if (device.topics.isNotEmpty)
            Text(
                '${getTranslated('platform_admin_device_topics', context)!}: ${listed(context, <String>[
                      for (final String topic in device.topics)
                        PlatformAdminTexts.topic(context, topic),
                    ])}',
                style: about),
        ]);
  }
}

/// A phone, its bell lit where the alerts reach it. The one in the hand is the brightest.
class _Phone extends StatelessWidget {
  const _Phone({required this.isReached, this.isThisOne = false});

  final bool isReached;
  final bool isThisOne;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);

    return ExcludeSemantics(
      child: Container(
        width: 42,
        height: 72,
        decoration: BoxDecoration(
          color: isThisOne ? null : palette.surface,
          gradient: isThisOne ? light.lampGradient : null,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
              width: 2,
              color: isReached ? palette.accent : palette.strongBorder),
        ),
        child: Column(children: <Widget>[
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 12,
            height: 3,
            decoration: BoxDecoration(
              color: isReached ? palette.accent : palette.strongBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Icon(
                isReached
                    ? Icons.notifications_none_rounded
                    : Icons.notifications_off_outlined,
                size: 20,
                color: isThisOne
                    ? light.onLamp
                    : isReached
                        ? palette.accent
                        : palette.mutedText),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}
