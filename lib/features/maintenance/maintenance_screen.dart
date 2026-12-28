import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/paused_market_notice.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The shop with its candle blown out while the platform works on it: why, which market, whom to call, and a look whether it is
/// light again. It looks by itself as well whenever the app comes back to the front.
class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen>
    with WidgetsBindingObserver {
  bool _isLooking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _enterIfOpen();
  }

  /// Whether the platform is at work still; if it is not, the seller goes in.
  Future<bool> _enterIfOpen() async {
    final SplashController splash =
        Provider.of<SplashController>(context, listen: false);
    if (!await splash.initConfig()) return true;

    final MaintenanceMode? work = splash.configModel?.maintenanceModeData;
    if (work?.maintenanceStatus == 1 &&
        work?.selectedMaintenanceSystem?.vendorApp == 1) {
      return true;
    }
    final BuildContext app = Get.context!;
    if (!app.mounted) return false;
    final bool isSignedIn =
        Provider.of<AuthController>(app, listen: false).isLoggedIn();
    await Navigator.of(app).pushReplacement(MaterialPageRoute<void>(
        builder: (_) =>
            isSignedIn ? const DashboardScreen() : const AuthScreen()));

    return false;
  }

  Future<void> _look() async {
    setState(() => _isLooking = true);
    final bool isStillDark = await _enterIfOpen();
    if (!mounted) return;
    setState(() => _isLooking = false);
    if (isStillDark) {
      showCustomSnackBarWidget(
          getTranslated('still_under_maintenance', context), context,
          sanckBarType: SnackBarType.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel? config =
        Provider.of<SplashController>(context).configModel;
    final MaintenanceMessages? messages =
        config?.maintenanceModeData?.maintenanceMessages;
    Provider.of<SplashController>(context, listen: false)
        .setMaintenanceContext(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) =>
          Provider.of<SplashController>(context, listen: false)
              .removeMaintenanceContext(),
      child: LavkooGateWidget(
        title: _said(messages?.maintenanceMessage, 'maintenance_title'),
        note: _said(messages?.messageBody, 'maintenance_body'),
        standing: const LavkooSceneWidget(LavkooScene.candleOut,
            size: LavkooGateWidget.height),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Which market is stopped, for a seller who works in more than one (K-V4). Draws nothing unless the server named the
              // market this seller is working in, so the screen a single-market platform shows is unchanged.
              const PausedMarketNotice(),
              const SizedBox(height: 8),
              LavkooBusyButtonWidget(
                isBusy: _isLooking,
                onPressed: _look,
                icon: Icons.refresh_rounded,
                text: getTranslated('check_again', context)!,
              ),
              if (_ways(config, messages) case final List<Widget> ways
                  when ways.isNotEmpty) ...<Widget>[
                const SizedBox(height: 34),
                LavkooRowsWidget(
                    margin: EdgeInsets.zero,
                    title: getTranslated('any_query_feel_free_to_call', context),
                    children: ways),
              ],
            ]),
      ),
    );
  }

  List<Widget> _ways(ConfigModel? config, MaintenanceMessages? messages) =>
      <Widget>[
        if (messages?.businessNumber == 1)
          _way(Icons.call_rounded, 'phone', config?.companyPhone, 'tel'),
        if (messages?.businessEmail == 1)
          _way(Icons.mail_outline_rounded, 'email', config?.companyEmail,
              'mailto'),
      ];

  Widget _way(IconData icon, String name, String? to, String scheme) =>
      LavkooRowWidget(
        icon: icon,
        title: getTranslated(name, context)!,
        note: lavkooApart(to ?? ''),
        trailing: Icon(Icons.open_in_new_rounded,
            size: 19, color: LavkooPalette.of(context).mutedText),
        onTap: () => openOutside(context, '$scheme:$to'),
      );

  String _said(String? message, String otherwise) =>
      (message ?? '').isNotEmpty ? message! : getTranslated(otherwise, context)!;
}
