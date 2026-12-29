import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/helper/app_health_reporter.dart';

/// Where an error that nobody caught is told, so a crash on a seller's phone is visible without waiting for a phone call: its trace goes to
/// Crashlytics, and its count, sent on the next launch, to the server, which makes the crash-free RATE of the monitoring console out of it.
///
/// Crashlytics is there only where Firebase has started, and asking for it elsewhere is an error of its own. The app asked before its first
/// page, so on such a phone it never got to one; the phone counts now and tells no more.
abstract final class CrashReports {
  static Future<void> start() async {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      _send((FirebaseCrashlytics reports) =>
          reports.recordFlutterFatalError(details));
    };
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      tell(error, stack);

      return true;
    };
    if (_areTaken) {
      await FirebaseCrashlytics.instance
          .setCrashlyticsCollectionEnabled(!kDebugMode);
    }
  }

  static void tell(Object error, StackTrace stack) =>
      _send((FirebaseCrashlytics reports) =>
          reports.recordError(error, stack, fatal: true));

  static bool get _areTaken => Firebase.apps.isNotEmpty;

  static void _send(void Function(FirebaseCrashlytics reports) trace) {
    if (_areTaken) trace(FirebaseCrashlytics.instance);
    AppHealthReporter.recordCrash();
  }
}
