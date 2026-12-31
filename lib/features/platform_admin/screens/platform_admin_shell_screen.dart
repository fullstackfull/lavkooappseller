import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_second_factor_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sign_in_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_lock.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The root of everything the platform admin sees.
///
/// It is its own route, opened from the seller's login screen, or by a push of the
/// platform while the session is open, and left with its back: while it is shown
/// the seller app's tabs, menus and screens are not part of it, and the seller's
/// session, if it ever has one, is not read here. Which screen is shown follows the
/// state of the platform session alone: looking for the session of an earlier
/// launch, the sign-in, its second step, or the signed-in screens. A session the
/// server ends puts the admin back at the sign-in, from wherever they were. After a while out of sight
/// [PlatformAdminLock] asks for the second factor before any of it is shown again.
class PlatformAdminShellScreen extends StatefulWidget {
  /// Whether the shell opens on the alerts, which is what a push of the platform is about.
  final bool atAlerts;

  const PlatformAdminShellScreen({super.key, this.atAlerts = false});

  @override
  State<PlatformAdminShellScreen> createState() => _PlatformAdminShellScreenState();
}

class _PlatformAdminShellScreenState extends State<PlatformAdminShellScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  /// Looks for the session of an earlier launch, unless whoever opened the shell has found it already.
  void _restoreSession() {
    final PlatformAdminController controller = Provider.of<PlatformAdminController>(context, listen: false);
    if (controller.stage != PlatformAdminStage.signedIn) controller.restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) => PlatformAdminLock(
        controller: controller,
        child: switch (controller.stage) {
          PlatformAdminStage.restoring => LavkooGateWidget(
              plate: getTranslated('platform_admin_title', context),
              title: getTranslated('platform_admin_opening', context)!,
              onBack: () => Navigator.maybePop(context),
              child: const Padding(
                  padding: EdgeInsets.only(top: 12), child: PlatformAdminLoader()),
            ),
          PlatformAdminStage.restoreFailed => Scaffold(
              appBar: CustomAppBarWidget(title: getTranslated('platform_admin_title', context)),
              body: PlatformAdminFailureView(failure: controller.restoreFailure!, onRetry: controller.restoreSession),
            ),
          PlatformAdminStage.signedOut || PlatformAdminStage.signingIn => const PlatformAdminSignInScreen(),
          PlatformAdminStage.secondFactor => const PlatformAdminSecondFactorScreen(),
          PlatformAdminStage.signedIn => PlatformAdminHomeScreen(atAlerts: widget.atAlerts),
        },
      ),
    );
  }
}
