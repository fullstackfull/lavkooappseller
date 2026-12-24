import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/maintenance/maintenance_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_push.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/notification/models/notification_body.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/notification/notification_market.dart';
import 'package:syriacosmeticsmanger/notification/notification_screens.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../firebase_options.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

class MyNotification {

  static Future<void> initialize(FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
    var androidInitialize = const AndroidInitializationSettings('notification_icon');
    var iOSInitialize = const DarwinInitializationSettings();
    var initializationsSettings = InitializationSettings(android: androidInitialize, iOS: iOSInitialize);
    flutterLocalNotificationsPlugin.initialize(settings: initializationsSettings, onDidReceiveNotificationResponse: (NotificationResponse data) async {


      try{
        if(data.payload != null && data.payload!.isNotEmpty) {
          if (_openPlatformPush(PlatformAdminPush.of(jsonDecode(data.payload!)))) {
            return;
          }
          open(NotificationBody.fromJson(jsonDecode(data.payload!)));
        }
      } catch (e) {
        if (kDebugMode) {
          print(e);
        }
      }
      return;
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('======================================');
      debugPrint('FCM FOREGROUND MESSAGE');
      debugPrint('Notification: ${message.notification?.toMap()}');
      debugPrint('Data: ${message.data}');
      debugPrint('======================================');

      // A chat push while the app is open now refreshes the conversation and
      // the inbox instead of only raising a banner.
      if (message.data['type'] == 'chatting') {
        final BuildContext? chatContext = Get.context;
        // The device stays registered for pushes after a sign-out, so a chat
        // arriving while the seller sits on the login screen used to fire two
        // authenticated requests with no credential — two 401s, and a session
        // wipe on top of the screen they were already looking at.
        if (chatContext != null &&
            chatContext.mounted &&
            Provider.of<AuthController>(chatContext, listen: false).isLoggedIn()) {
          final int? fromUserId = int.tryParse(message.data['customer_id']?.toString() ??
              message.data['delivery_man_id']?.toString() ?? '');
          try {
            await Provider.of<ChatController>(chatContext, listen: false)
                .onIncomingChatMessage(chatContext, fromUserId: fromUserId);
          } catch (e) {
            debugPrint('Chat refresh from push failed: $e');
          }
        }
      }

      if (message.data['type'] == 'maintenance_mode') {
        final SplashController splashProvider =
        Provider.of<SplashController>(
          Get.context!,
          listen: false,
        );

        await splashProvider.initConfig();

        final ConfigModel? config =
            splashProvider.configModel;

        final bool isMaintenanceRoute =
        splashProvider.isMaintenanceModeScreen();

        if (config?.maintenanceModeData?.maintenanceStatus == 1 &&
            config?.maintenanceModeData?.selectedMaintenanceSystem?.vendorApp == 1) {
          Navigator.of(Get.context!).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const MaintenanceScreen(),
              settings: const RouteSettings(
                name: 'MaintenanceScreen',
              ),
            ),
          );
        } else if (isMaintenanceRoute) {
          final AuthController authController =
          Provider.of<AuthController>(
            Get.context!,
            listen: false,
          );

          if (authController.isLoggedIn()) {
            Navigator.of(Get.context!).pushReplacement(
              MaterialPageRoute(
                builder: (_) => const DashboardScreen(),
              ),
            );
          } else {
            Navigator.of(Get.context!).pushReplacement(
              MaterialPageRoute(
                builder: (_) => const LoginScreen(),
              ),
            );
          }
        }

        return;
      }

      // Show notification when app is OPEN
      await showNotification(
        message,
        flutterLocalNotificationsPlugin,
        false,
      );
    });


    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message)  async {
      if (kDebugMode) {
        debugPrint("onOpenApp: ${message.notification?.title}/${message.toMap()}/${message.notification?.titleLocKey}");
      }
      if (_openPlatformPush(PlatformAdminPush.of(message.data, sentTo: message.from))) {
        return;
      }
      open(message.data.isNotEmpty ? NotificationBody.fromJson(message.data) : null, legacyOrderKey: message.notification?.titleLocKey);

      if(message.data['type'] == 'maintenance_mode') {
        final SplashController splashProvider = Provider.of<SplashController>(Get.context!,listen: false);
        await splashProvider.initConfig();

        ConfigModel? config = Provider.of<SplashController>(Get.context!,listen: false).configModel;

        bool isMaintenanceRoute = Provider.of<SplashController>(Get.context!,listen: false).isMaintenanceModeScreen();

        debugPrint("--------(NOTIFICATION HELPER)-----------${Provider.of<SplashController>(Get.context!, listen: false).isMaintenanceModeScreen()}-------");

        if(config?.maintenanceModeData?.maintenanceStatus == 1 && (config?.maintenanceModeData?.selectedMaintenanceSystem?.vendorApp == 1)) {
          Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(
            builder: (_) => const MaintenanceScreen(),
            settings: const RouteSettings(name: 'MaintenanceScreen'),
          ));
        }else if (isMaintenanceRoute) {
          final AuthController authController = Provider.of<AuthController>(Get.context!, listen: false);
          if(authController.isLoggedIn()) {
            Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(builder: (_) => const DashboardScreen()));
          } else {
            Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
          }
        }
      }

    });
  }

  /// The push of the platform that started the app, kept until the app has a first screen to open it over.
  static PlatformAdminPush? _platformPushThatStartedTheApp;

  /// Keeps the push that started the app when it is the platform's, and answers whether it is: it is then not the shop's to open.
  static bool keepsForThePlatform(RemoteMessage message) {
    _platformPushThatStartedTheApp = PlatformAdminPush.of(message.data, sentTo: message.from);

    return _platformPushThatStartedTheApp != null;
  }

  /// Opens the push of the platform that started the app, once. The splash calls it after it has left for the seller's own first screen,
  /// so that the platform's screens lie over it, and never where it stopped at an update or at the maintenance screen.
  static void openWhatThePlatformSent() {
    final PlatformAdminPush? push = _platformPushThatStartedTheApp;
    _platformPushThatStartedTheApp = null;
    _openPlatformPush(push);
  }

  /// Hands a push of the platform to the platform's own opener, and answers whether it was one. It is never read as a notification of the
  /// shop, not even where the platform's opener opens nothing: its market is the operator's to see and not the shop's (GCC-20).
  static bool _openPlatformPush(PlatformAdminPush? push) {
    final NavigatorState? navigator = Get.navigator;
    if (push != null && navigator != null) {
      push.open(navigator);
    }

    return push != null;
  }

  /// Opens the screen a notification is about (NotificationRoute): from the data it carries, in whatever language its title is written, and
  /// in the market the notification is about rather than the one the app happens to be showing (NotificationMarket).
  ///
  /// Public because a `lavkooseller://` link opens through this same door (K-11): a link and a push about the same thing must land on one
  /// decision and one opener, or a screen added to one path quietly stays missing from the other.
  static Future<void> open(NotificationBody? payload, {String? legacyOrderKey}) async {
    final NavigatorState? navigator = Get.navigator;
    if (navigator == null) {
      return;
    }

    final bool signedIn = Provider.of<AuthController>(navigator.context, listen: false).isLoggedIn();
    final Widget? screen = NotificationScreens.of(payload, signedIn: signedIn, legacyOrderKey: legacyOrderKey);

    if (screen == null) {
      return;
    }

    if (!await marketIsReady(payload)) {
      return;
    }

    // `navigator` is a NavigatorState and not a BuildContext, but the market switch above is awaited, so the app may have been torn down
    // while it ran.
    if (navigator.mounted) {
      navigator.push(MaterialPageRoute(builder: (BuildContext context) => screen));
    }
  }

  /// Puts the app in the market the notification is about, and answers whether its screen may be opened at all.
  ///
  /// A notification about another market opened as-is would ask that market's order of THIS market's storefront, and the server would
  /// answer -- correctly -- that no such order exists. So the market is changed first. A market the seller is not granted opens nothing:
  /// switching would set a header the server refuses and not switching would ask the wrong market, and both of those end in a screen that
  /// is wrong without saying so.
  ///
  /// False on a switch that did not take, because the market is the one thing the screen cannot be wrong about.
  static Future<bool> marketIsReady(NotificationBody? payload) async {
    if (!GetIt.instance.isRegistered<SellerMarketController>()) {
      return true;
    }

    final SellerMarketController markets = GetIt.instance<SellerMarketController>();
    final NotificationMarketDecision decision = NotificationMarket.decide(
      payload,
      current: markets.market,
      grant: markets.grant,
      marketNamed: markets.marketNamed,
    );

    if (!decision.mayOpen) {
      return false;
    }
    if (!decision.mustSwitch) {
      return true;
    }

    return markets.choose(decision.market!);
  }


  static Future<void> showNotification(
      RemoteMessage message,
      FlutterLocalNotificationsPlugin fln,
      bool data,
      ) async {
    try {
      final String title =
          message.notification?.title ??
              message.data['title']?.toString() ??
              '';

      final String body =
          message.notification?.body ??
              message.data['body']?.toString() ??
              '';

      debugPrint('Notification title: $title');
      debugPrint('Notification body: $body');

      if (title.isEmpty && body.isEmpty) {
        debugPrint('FCM: notification has no title or body');
        return;
      }

      final dynamic imageValue = message.data['image'];

      final String? image =
      imageValue != null &&
          imageValue.toString().isNotEmpty
          ? (imageValue.toString().startsWith('http')
          ? imageValue.toString()
          : '${AppConstants.baseUrl}/storage/app/public/notification/$imageValue')
          : null;

      if (image != null && image.isNotEmpty) {
        try {
          await showBigPictureNotificationHiddenLargeIcon(
            title,
            body,
            message.data,
            image,
            fln,
          );
          return;
        } catch (e) {
          debugPrint('Notification image error: $e');
        }
      }

      await showBigTextNotification(
        title,
        body,
        message.data,
        fln,
      );
    } catch (e) {
      debugPrint('Show notification error: $e');
    }
  }


  static Future<void> showBigTextNotification(String? title, String body, Map<String, dynamic> data, FlutterLocalNotificationsPlugin fln) async {
    BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
      body, htmlFormatBigText: true,
      contentTitle: title, htmlFormatContentTitle: true,
    );
    AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'notifications',
        'Notifications', importance: Importance.max,
      styleInformation: bigTextStyleInformation, priority: Priority.max, playSound: true,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show( id: 0, title: title, body: body, notificationDetails: platformChannelSpecifics, payload: jsonEncode(data));
  }

  static Future<void> showBigPictureNotificationHiddenLargeIcon(String? title, String? body, Map<String, dynamic> data, String image, FlutterLocalNotificationsPlugin fln) async {
    final String largeIconPath = await _downloadAndSaveFile(image, 'largeIcon');
    final String bigPicturePath = await _downloadAndSaveFile(image, 'bigPicture');
    final BigPictureStyleInformation bigPictureStyleInformation = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath), hideExpandedLargeIcon: true,
      contentTitle: title, htmlFormatContentTitle: true,
      summaryText: body, htmlFormatSummaryText: true,
    );
    final AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'notifications',
      'Notifications',
      largeIcon: FilePathAndroidBitmap(largeIconPath), priority: Priority.max, playSound: true,
      styleInformation: bigPictureStyleInformation, importance: Importance.max,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    final NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(id: 0, title: title, body: body, notificationDetails: platformChannelSpecifics, payload: jsonEncode(data));
  }

  static Future<String> _downloadAndSaveFile(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final Response response = await Dio().get(url, options: Options(responseType: ResponseType.bytes));
    final File file = File(filePath);
    await file.writeAsBytes(response.data);
    return filePath;
  }

}
@pragma('vm:entry-point')
Future<void> myBackgroundMessageHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint(
    'FCM BACKGROUND: '
        '${message.notification?.title} / '
        '${message.notification?.body} / '
        '${message.data}',
  );
}
