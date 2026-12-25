import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/paused_market_notice.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:url_launcher/url_launcher.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> with WidgetsBindingObserver {

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final SplashController splashController = Provider.of<SplashController>(context, listen: false);
      splashController.initConfig().then((bool isSuccess) {
        if(isSuccess){
          final config = splashController.configModel!;
          final bool stillUnderMaintenance = config.maintenanceModeData?.maintenanceStatus == 1 &&
              config.maintenanceModeData?.selectedMaintenanceSystem?.vendorApp == 1;
          if(!stillUnderMaintenance) {
            if(Provider.of<AuthController>(Get.context!, listen: false).isLoggedIn()) {
              Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const DashboardScreen()));
            } else{
              Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const AuthScreen()));
            }
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashController>(context).configModel;
    final messages = configModel?.maintenanceModeData?.maintenanceMessages;
    Provider.of<SplashController>(context, listen: false).setMaintenanceContext(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        Provider.of<SplashController>(context,listen: false).removeMaintenanceContext();
        return;
      },
      child: LavkooGateWidget(
        title: _said(messages?.maintenanceMessage, 'maintenance_title'),
        note: _said(messages?.messageBody, 'maintenance_body'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // WHICH market is stopped, for a seller who works in more than one (K-V4). Draws nothing unless the server named the
          // market this seller is working in, so the screen a single-market platform shows is unchanged.
          const PausedMarketNotice(),

          if (messages?.businessEmail == 1 || messages?.businessNumber == 1) ...[
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Text(getTranslated('any_query_feel_free_to_call', context)!,
              style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: LavkooPalette.of(context).mutedText)),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            _WayToReachWidget(icon: Icons.call_outlined, text: configModel?.companyPhone ?? '', scheme: 'tel'),
            _WayToReachWidget(icon: Icons.mail_outline_rounded, text: configModel?.companyEmail ?? '', scheme: 'mailto'),
          ],
        ]),
      ),
    );
  }

  String _said(String? message, String otherwise) =>
      (message ?? '').isNotEmpty ? message! : getTranslated(otherwise, context)!;
}

class _WayToReachWidget extends StatelessWidget {
  const _WayToReachWidget({required this.icon, required this.text, required this.scheme});

  final IconData icon;
  final String text;
  final String scheme;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      corner: LavkooShape.inner,
      onTap: () => launchUrl(Uri.parse('$scheme:$text'), mode: LaunchMode.externalApplication),
      child: Row(children: [
        Icon(icon, color: palette.primary, size: 22),
        const SizedBox(width: 12),
        Expanded(child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(text, textDirection: TextDirection.ltr, style: robotoMedium.copyWith(fontSize: 15, color: palette.text)),
        )),
      ]),
    );
  }
}
