import 'dart:convert';
import 'dart:io';

// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// The folder where the app of this test keeps its files.
late Directory filesOfThePhone;

/// What the whole app asks of a phone before it can start, answered on a computer: a folder of its own for its files, which is gone when
/// the test is over, and nothing for the rest. A device answers these itself, so `integration_test` never comes here.
Future<Directory> beAPhone(TestWidgetsFlutterBinding binding) async {
  final Directory files = await Directory.systemTemp.createTemp('a-phone-');
  addTearDown(() => files.deleteSync(recursive: true));
  filesOfThePhone = files;
  addTearDown(() {
    if (files.existsSync()) files.deleteSync(recursive: true);
  });
  final TestDefaultBinaryMessenger phone = binding.defaultBinaryMessenger;

  TestFirebaseCoreHostApi.setUp(_AFirebaseWithACrashReporter());
  AndroidFlutterLocalNotificationsPlugin.registerWith();
  phone.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall _) async => files.path);
  phone.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (MethodCall _) async => true);
  phone.setMockMethodCallHandler(const MethodChannel(_crashReporter),
      (MethodCall _) async => _reportsNothing);
  phone.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      (MethodCall call) async => switch (call.method) {
            'requestPermissions' => <int, int>{
                for (final Object? one in call.arguments as List<Object?>)
                  one! as int: _granted
              },
            _ => _granted,
          });
  phone.allMessagesHandler =
      (String channel, MessageHandler? handler, ByteData? message) async {
    if (handler != null) {
      return handler(message);
    }
    if (channel == 'flutter/assets') {
      return phone.delegate.send(channel, message);
    }
    final MethodCodec codec = channel.startsWith('flutter/')
        ? const JSONMethodCodec()
        : const StandardMethodCodec();

    return codec.encodeSuccessEnvelope(null);
  };

  await readTheAppsOwnFonts();

  return files;
}

/// Without them every letter of a test is a square, and a line that fits a phone does not fit here.
Future<void> readTheAppsOwnFonts() async {
  final List<dynamic> families =
      jsonDecode(await rootBundle.loadString('FontManifest.json'))
          as List<dynamic>;
  for (final Map<String, dynamic> family
      in families.cast<Map<String, dynamic>>()) {
    final FontLoader loader = FontLoader(family['family'] as String);
    for (final dynamic font in family['fonts'] as List<dynamic>) {
      loader.addFont(
          rootBundle.load((font as Map<String, dynamic>)['asset'] as String));
    }
    await loader.load();
  }
}

/// `PermissionStatus.granted`, as the plugin sends it.
const int _granted = 1;

const String _crashReporter = 'plugins.flutter.io/firebase_crashlytics';

const Map<String, Object?> _reportsNothing = <String, Object?>{
  'isCrashlyticsCollectionEnabled': false
};

/// What `setupFirebaseCoreMocks()` answers, and what the crash reporter of a phone says of itself as well: the app asks it before its first page.
class _AFirebaseWithACrashReporter implements TestFirebaseCoreHostApi {
  final MockFirebaseApp _asUsual = MockFirebaseApp();

  @override
  Future<CoreInitializeResponse> initializeApp(
      String appName, CoreFirebaseOptions initializeAppRequest) async {
    final CoreInitializeResponse made =
        await _asUsual.initializeApp(appName, initializeAppRequest);

    return CoreInitializeResponse(
        name: made.name, options: made.options, pluginConstants: _constants);
  }

  @override
  Future<List<CoreInitializeResponse>> initializeCore() async =>
      <CoreInitializeResponse>[
        for (final CoreInitializeResponse made
            in await _asUsual.initializeCore())
          CoreInitializeResponse(
              name: made.name,
              options: made.options,
              pluginConstants: _constants),
      ];

  @override
  Future<CoreFirebaseOptions> optionsFromResource() =>
      _asUsual.optionsFromResource();

  static const Map<String, Object?> _constants = <String, Object?>{
    _crashReporter: _reportsNothing,
  };
}
