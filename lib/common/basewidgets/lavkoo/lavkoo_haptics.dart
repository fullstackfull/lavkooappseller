import 'dart:async';

import 'package:flutter/services.dart';

/// What the hand feels. One word for each thing that happens, so that the same thing feels the same on
/// every page. Never while a page scrolls by itself or under the finger.
abstract final class LavkooHaptics {
  /// Another part, another day of a chart, one step more or less.
  static void selection() => unawaited(HapticFeedback.selectionClick());

  /// A small act: a card opened, a sheet pulled up.
  static void light() => unawaited(HapticFeedback.lightImpact());

  /// A swipe has gone far enough: letting go does it.
  static void threshold() => unawaited(HapticFeedback.mediumImpact());

  /// The server has done it.
  static void success() => unawaited(HapticFeedback.successNotification());

  /// Something is still missing before it can be asked for.
  static void warning() => unawaited(HapticFeedback.warningNotification());

  /// The server has refused it, or it did not get there.
  static void error() => unawaited(HapticFeedback.errorNotification());
}
