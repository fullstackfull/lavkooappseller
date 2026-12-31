import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Keeps the pages of the platform out of screenshots, recordings and the pictures of the open apps, on Android, which has
/// a switch for it. An iPhone has none, so there it does nothing.
///
/// The switch is the window's, which the seller's pages share: it is on while a shell is open and off once the last closed.
abstract final class PlatformAdminScreenGuard {
  static const MethodChannel channel =
      MethodChannel('lavkoo/platform_admin_screen');

  static int _open = 0;

  static void shellOpened() {
    if (++_open == 1) _set(isSecure: true);
  }

  static void shellClosed() {
    if (--_open == 0) _set(isSecure: false);
  }

  static Future<void> _set({required bool isSecure}) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    try {
      await channel.invokeMethod<void>('setSecure', isSecure);
    } on MissingPluginException {
      // An app whose native half is older than this one: the pages are shown as they were before.
      return;
    }
  }
}
