import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_monogram_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/maintenance/maintenance_screen.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/member/screens/member_shell_screen.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/update/screen/update_screen.dart';
import 'package:syriacosmeticsmanger/helper/network_info.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/notification/models/notification_body.dart';
import 'package:syriacosmeticsmanger/notification/my_notification.dart';
import 'package:syriacosmeticsmanger/notification/notification_screens.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

/// The first moment of the app: the house by night with its two rings. A light runs round them until the shop answers, then they
/// link; if nobody answers they come apart, and the page says what to do.
class SplashScreen extends StatefulWidget {
  final NotificationBody? body;
  const SplashScreen({super.key, this.body});
  @override
  SplashScreenState createState() => SplashScreenState();
}

/// How far the first question to the shop has come.
enum _Answer { awaited, given, missing }

class SplashScreenState extends State<SplashScreen> {
  _Answer _answer = _Answer.awaited;

  /// Whoever is signed in looks after a page of the shop and has no shop.
  bool _isMember = false;

  @override
  void initState() {
    super.initState();
    Provider.of<AuthController>(context, listen: false)
        .setUnAuthorize(false, update: false);
    initCall();
  }

  Future<void> initCall() async {
    if (mounted) setState(() => _answer = _Answer.awaited);
    NetworkInfo.checkConnectivity(context);

    final bool isAnswered =
        await Provider.of<SplashController>(context, listen: false)
            .initConfig();
    if (mounted) {
      setState(() => _answer = isAnswered ? _Answer.given : _Answer.missing);
    }
    if (!isAnswered) return;

    final BuildContext app = Get.context!;
    if (!app.mounted) return;
    _isMember =
        !Provider.of<AuthController>(app, listen: false).isLoggedIn() &&
            await _findsAMember();
    if (!app.mounted) return;
    final SplashController splash =
        Provider.of<SplashController>(app, listen: false);
    unawaited(splash.getBusinessPagesList('default'));
    // This one is asked of a shop, and its refusal would lead a member to the sign-in.
    if (!_isMember) splash.initShippingTypeList(app, '');
    Timer(const Duration(seconds: 1), _goOn);
  }

  static Future<bool> _findsAMember() async =>
      await MemberSession.ofTheApp?.restore() ?? false;

  /// Whether this version may no longer be used on this kind of phone. The platform's own switch stands beside the minimum it
  /// published and never instead of it: a minimum typed one digit too high used to lock every seller out before the login screen,
  /// and the only way back was to type another number. A null switch, which is every platform that sends none, leaves the gate
  /// where it was (K-V5, Discovery E19-F06).
  bool _isTooOld(ConfigModel? config) {
    final SellerAppVersionControl? appVersion = config?.sellerAppVersionControl;
    String? minimumVersion = '0';
    int? versionGateStatus;
    if (Platform.isAndroid) {
      minimumVersion = appVersion?.forAndroid?.version ?? '0';
      versionGateStatus = appVersion?.forAndroid?.status;
    } else if (Platform.isIOS) {
      minimumVersion = appVersion?.forIos?.version ?? '0';
      versionGateStatus = appVersion?.forIos?.status;
    }

    return AppVersion.refusesEntryUntilUpdated(minimumVersion: minimumVersion, publishedStatus: versionGateStatus);
  }

  static bool _isClosedForWork(ConfigModel? config) =>
      config?.maintenanceModeData?.maintenanceStatus == 1 &&
      config?.maintenanceModeData?.selectedMaintenanceSystem?.vendorApp == 1;

  static void _open(Widget page, {RouteSettings? settings}) =>
      Navigator.of(Get.context!).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => page, settings: settings));

  Future<void> _goOn() async {
    final ConfigModel? config =
        Provider.of<SplashController>(Get.context!, listen: false).configModel;

    if (_isTooOld(config)) return _open(const UpdateScreen());
    if (_isClosedForWork(config)) {
      return _open(const MaintenanceScreen(),
          settings: const RouteSettings(name: 'MaintenanceScreen'));
    }
    await _enter();
  }

  /// The screen a notification opens is NotificationScreens' to say, and it is the same list the opener used while the app is running
  /// asks (K-11). There were two lists here and they disagreed: this one switched on the type alone, so an order notice carrying an
  /// order number and no type -- which is most of them -- opened the notification LIST when it started the app and the ORDER when the
  /// app was already running, and an order notice with a type and no number crashed on `int.parse` of the word "null". A notification
  /// that was tapped and names no screen this build knows still opens the list it is in: the seller tapped something and has to land
  /// somewhere about it.
  Future<void> _enter() async {
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    final bool isSignedIn = auth.isLoggedIn();
    final Widget? fromNotification = widget.body != null && isSignedIn
        ? (NotificationScreens.of(widget.body, signedIn: true) ??
            const NotificationScreen())
        : null;

    if (fromNotification != null &&
        await MyNotification.marketIsReady(widget.body)) {
      _open(fromNotification);
    } else if (isSignedIn) {
      if (!mounted) return;
      unawaited(auth.updateToken(context));
      _open(const DashboardScreen());
    } else if (_isMember) {
      // As after a sign-in: a late refusal of a seller's question is not theirs.
      auth.setUnAuthorize(true, update: false);
      _open(const MemberShellScreen());
    } else {
      // A deep link or a push lands here too when there is no session: every one of those screens fetches on open, so following it
      // signed out meant a 401 and a bounce, rather than a login screen.
      _open(const AuthScreen());
    }

    // A push of the platform that started the app asks for the platform's own session, whoever the shop is or is not.
    MyNotification.openWhatThePlatformSent();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Theme(
          data: lavkooTheme(Brightness.dark,
              languageCode: LavkooType.languageCode),
          child: Scaffold(
            body: Stack(fit: StackFit.expand, children: <Widget>[
              const _NightOfTheHouse(),
              SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Hero(
                              tag: 'logo',
                              child: LavkooLogoWidget(
                                  height: 76, onDark: true)),
                          const SizedBox(height: 34),
                          _rings(context),
                        ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _rings(BuildContext context) => switch (_answer) {
        _Answer.awaited => LavkooRingsWidget(
            width: 92, label: getTranslated('loading', context)),
        _Answer.given => const SizedBox(
            height: 92,
            child: LavkooStripWidget(LavkooStrip.ringsLink, height: 92)),
        _Answer.missing => _NobodyAnswers(onRetry: initCall),
      };
}

class _NightOfTheHouse extends StatelessWidget {
  const _NightOfTheHouse();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: LavkooLight.day.stage),
        ),
        child: Stack(fit: StackFit.expand, children: <Widget>[
          const PositionedDirectional(
            end: -120,
            bottom: -60,
            child: LavkooMonogramWidget(width: 420),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(radius: .8, colors: <Color>[
                LavkooPalette.dark.accent.withValues(alpha: .2),
                LavkooPalette.dark.accent.withValues(alpha: 0),
              ]),
            ),
          ),
        ]),
      );
}

/// Without this the app sat on the logo for ever whenever the shop could not be reached, with no way out but to close it by force.
class _NobodyAnswers extends StatelessWidget {
  const _NobodyAnswers({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      const LavkooSceneWidget(LavkooScene.ringsApart, size: 132),
      const SizedBox(height: 14),
      Text(getTranslated('connection_failed_title', context)!,
          textAlign: TextAlign.center,
          style: LavkooType.words(21, FontWeight.w800, palette.text)),
      const SizedBox(height: 6),
      Text(getTranslated('connection_failed_message', context)!,
          textAlign: TextAlign.center,
          style: LavkooType.note.copyWith(
              fontSize: 15, height: 1.6, color: palette.secondText)),
      const SizedBox(height: 26),
      FilledButton.icon(
        style: FilledButton.styleFrom(
            minimumSize: const Size(190, LavkooShape.touch + 4)),
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded, size: 20),
        label: Text(getTranslated('retry', context)!),
      ),
    ]);
  }
}
