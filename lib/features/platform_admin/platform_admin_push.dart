import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_config.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_shell_screen.dart';

/// A push of the platform: that an alert stands in one of its markets.
///
/// It is told apart from the shop's own pushes because it must never be opened as
/// one of them. It carries a market, the code of an alert and a count -- a lock
/// screen is not private -- so the thing it is about is asked for by the operator
/// who opens it, from the alerts, with the session of the platform.
///
/// It arrives at a phone and not at a person. Who is holding the phone is asked
/// before anything is shown: [open] wants the session of the platform to be open
/// here, and that session to include the alerts and the market of the push. For
/// anybody else, and for a session that has ended, it opens nothing.
class PlatformAdminPush {
  /// The market it is about, in capitals. Null for a push of the platform that
  /// names none this app can read, which opens nothing.
  final String? market;

  const PlatformAdminPush({this.market});

  /// What every topic of the platform starts with. A push says which topic it was
  /// sent to, except the one a phone shows again by itself while the app is open.
  static const String _topics = '/topics/';
  static const String _topicsOfThePlatform = '/topics/lavkoo_pa_';

  /// What a push of the platform carries, and all it carries.
  static const List<String> _carried = <String>['market', 'code', 'count'];

  static final RegExp _marketCode = RegExp(r'^[A-Za-z]{2}$');

  /// The push of the platform in [data], or null when this is not one. [sentTo] is
  /// the topic it was sent to, where that is known: it settles whose the push is,
  /// and without it the push is known by what it carries.
  static PlatformAdminPush? of(Object? data, {String? sentTo}) {
    final Map<String, dynamic> carried = PlatformJson.map(data);
    final bool isOfThePlatform = sentTo != null && sentTo.startsWith(_topics)
        ? sentTo.startsWith(_topicsOfThePlatform)
        : _carried.every(carried.containsKey) && !carried.containsKey('type');
    if (!isOfThePlatform) return null;

    final String market = PlatformJson.string(carried['market'])?.trim() ?? '';

    return PlatformAdminPush(
      market: _marketCode.hasMatch(market) ? market.toUpperCase() : null,
    );
  }

  /// Opens the alerts of the market it is about, over whatever is on the screen,
  /// for an operator whose session of the platform is open on this phone.
  Future<void> open(
    NavigatorState navigator, {
    bool enabled = PlatformAdminConfig.enabled,
    PlatformAdminController Function() createController =
        _controllerFromLocator,
  }) async {
    final String? market = this.market;
    if (!enabled || market == null) return;

    final PlatformAdminController controller = createController();
    await controller.restoreSession();

    if (!navigator.mounted || !_mayOpenAlertsOf(market, controller)) {
      controller.dispose();
      return;
    }

    controller.selectMarket(market);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<PlatformAdminController>(
          create: (_) => controller,
          child: const PlatformAdminShellScreen(atAlerts: true),
        ),
      ),
    );
  }

  static PlatformAdminController _controllerFromLocator() =>
      GetIt.instance<PlatformAdminController>();

  static bool _mayOpenAlertsOf(
          String market, PlatformAdminController controller) =>
      controller.stage == PlatformAdminStage.signedIn &&
      controller.can(PlatformCapability.alerts) &&
      controller.canOpenMarket(market);
}
