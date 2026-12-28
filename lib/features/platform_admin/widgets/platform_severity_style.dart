import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';

/// How an alert's severity looks: the same light and icon wherever it is shown,
/// so that a count on a market card and an alert in the list read as one thing.
/// The light is never the only sign: the words are beside it.
abstract final class PlatformSeverityStyle {
  static LavkooUrgency urgency(String severity) => switch (severity) {
        PlatformSeverity.critical => LavkooUrgency.now,
        PlatformSeverity.warning => LavkooUrgency.soon,
        _ => LavkooUrgency.known,
      };

  static Color color(BuildContext context, String severity) => urgency(severity).inkOf(LavkooPalette.of(context));

  static IconData icon(String severity) => switch (severity) {
        PlatformSeverity.critical => Icons.priority_high_rounded,
        PlatformSeverity.warning => Icons.warning_amber_rounded,
        _ => Icons.info_outline,
      };
}
