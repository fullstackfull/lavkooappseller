import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_sign_out.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_session_tile.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The keys to the house of the platform: a tag for every phone this admin is signed in on, and the way to take each back.
///
/// Level 1 changes no business data: ending a session and signing out are the only two things on the platform shell that are
/// not a read.
class PlatformAdminSessionsScreen extends StatelessWidget {
  const PlatformAdminSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return RefreshIndicator(
            onRefresh: () => controller.loadSessions(force: true),
            color: palette.onPrimary,
            backgroundColor: palette.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              children: <Widget>[
                _WhoIsIn(name: controller.profile?.name ?? ''),
                const SizedBox(height: 20),
                ..._keys(context, controller),
                const SizedBox(height: 34),
                LavkooGraveButtonWidget(
                  icon: Icons.logout_rounded,
                  text: getTranslated('logout', context)!,
                  onPressed: () => signOutOfPlatformAdmin(context, controller),
                ),
                const SizedBox(height: 8),
                Text(
                  getTranslated('platform_admin_sign_out_here', context)!,
                  textAlign: TextAlign.center,
                  style: LavkooType.note
                      .copyWith(height: 1.5, color: palette.mutedText),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      );

  List<Widget> _keys(BuildContext context, PlatformAdminController controller) {
    final List<PlatformSessionModel>? sessions = controller.sessions;
    final PlatformAdminFailure? failure = controller.sessionsFailure;
    if (sessions == null) {
      return <Widget>[
        SizedBox(
          height: 320,
          child: failure == null
              ? const PlatformAdminLoader()
              : PlatformAdminFailureView(
                  failure: failure,
                  onRetry: () => controller.loadSessions(force: true)),
        ),
      ];
    }

    final bool isAnyEnding =
        controller.endingSessionId != null || controller.isEndingOtherSessions;
    final bool hasOthers =
        sessions.any((PlatformSessionModel session) => !session.isCurrent);

    return <Widget>[
      if (failure != null) ...<Widget>[
        PlatformAdminFailureBanner(failure: failure),
        const SizedBox(height: 14),
      ],
      if (sessions.isEmpty)
        PlatformAdminEmpty(
            scene: LavkooScene.lock,
            text: getTranslated('platform_admin_no_sessions', context)!),
      for (final PlatformSessionModel session in sessions)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: PlatformSessionTile(
            session: session,
            isEnding: controller.endingSessionId == session.id,
            onEnd: isAnyEnding
                ? null
                : () => _confirmEnd(context, controller, session),
          ),
        ),
      if (controller.can(PlatformCapability.sessions) && hasOthers)
        _EndOthersButton(
          isEnding: controller.isEndingOtherSessions,
          onPressed: controller.endingSessionId == null
              ? () => _confirmEndOthers(context, controller)
              : null,
        ),
    ];
  }

  Future<void> _confirmEnd(BuildContext context,
      PlatformAdminController controller, PlatformSessionModel session) async {
    final bool isConfirmed = await askThePlatformOperator(
      context,
      title: getTranslated('platform_admin_end_session', context)!,
      question: getTranslated('platform_admin_end_session_question', context)!,
      isGrave: true,
    );
    if (!isConfirmed || !context.mounted) return;

    final PlatformAdminFailure? failure =
        await controller.endSession(session.id);
    if (failure == null || !context.mounted) return;

    final bool isAlreadyOver =
        failure.kind == PlatformAdminFailureKind.sessionNotFound;
    showCustomSnackBarWidget(
      isAlreadyOver
          ? getTranslated('platform_admin_session_already_ended', context)
          : PlatformAdminTexts.failureTitle(context, failure),
      context,
      sanckBarType: isAlreadyOver ? SnackBarType.warning : SnackBarType.error,
    );
  }

  Future<void> _confirmEndOthers(
      BuildContext context, PlatformAdminController controller) async {
    final bool isConfirmed = await askThePlatformOperator(
      context,
      title: getTranslated('platform_admin_end_other_sessions', context)!,
      question:
          getTranslated('platform_admin_end_other_sessions_question', context)!,
      isGrave: true,
    );
    if (!isConfirmed || !context.mounted) return;

    final PlatformAdminResult<int>? result =
        await controller.endOtherSessions();
    if (result == null || !context.mounted) return;

    final PlatformAdminFailure? failure = result.failure;
    final int ended = result.value ?? 0;
    showCustomSnackBarWidget(
      failure != null
          ? PlatformAdminTexts.failureTitle(context, failure)
          : ended == 0
              ? getTranslated('platform_admin_no_other_sessions', context)
              : '${getTranslated('platform_admin_other_sessions_ended', context)!}: $ended',
      context,
      sanckBarType: failure != null
          ? SnackBarType.error
          : ended == 0
              ? SnackBarType.warning
              : SnackBarType.success,
    );
  }
}

/// Whose keys these are, and what a key opens.
class _WhoIsIn extends StatelessWidget {
  const _WhoIsIn({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
              '${getTranslated('platform_admin_signed_in_as', context)!} $name',
              style: LavkooType.words(21, FontWeight.w800, palette.text)
                  .copyWith(height: 1.35)),
          const SizedBox(height: 4),
          Text(getTranslated('platform_admin_keys_note', context)!,
              style: LavkooType.note
                  .copyWith(height: 1.6, color: palette.secondText)),
        ]);
  }
}

/// Ends every session of the admin but this one, for a lost phone. It is the one button of this screen that ends more than one
/// thing, so it asks first.
class _EndOthersButton extends StatelessWidget {
  final bool isEnding;
  final VoidCallback? onPressed;

  const _EndOthersButton({required this.isEnding, required this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: isEnding ? null : onPressed,
          icon: isEnding
              ? const SizedBox.square(
                  dimension: 20, child: LavkooBusyMarkWidget(size: 18))
              : const Icon(Icons.devices_other_outlined, size: 20),
          label: Text(
            getTranslated('platform_admin_end_other_sessions', context)!,
            textAlign: TextAlign.center,
          ),
        ),
      );
}
