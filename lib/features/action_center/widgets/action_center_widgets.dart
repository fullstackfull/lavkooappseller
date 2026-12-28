import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';

/// How bad, in one colour.
///
/// Kept in one place because the same four levels are read on the home card, in
/// the list and on the filter chips, and three slightly different palettes would
/// make the same insight look like three different things.
class InsightSeverity {
  static const List<String> order = <String>['critical', 'high', 'medium', 'low'];

  static Color color(BuildContext context, String severity) => switch (severity) {
        'critical' || 'high' || 'medium' => LavkooPalette.of(context).warning,
        _ => LavkooPalette.of(context).secondText,
      };
}

/// How pressing something is: the more so, the fuller the mark is lit. Its name is there for whoever hears the page.
class SeverityMarkWidget extends StatelessWidget {
  final String severity;
  const SeverityMarkWidget({super.key, required this.severity});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color color = InsightSeverity.color(context, severity);
    final bool isCritical = severity == 'critical';

    return Semantics(
      label: getTranslated('severity_$severity', context) ?? severity,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isCritical ? palette.badge : color.withValues(alpha: severity == 'high' ? .16 : .07),
          shape: BoxShape.circle,
          border: severity == 'high' ? Border.all(color: palette.accent) : null,
        ),
        child: Icon(
            switch (severity) {
              'critical' => Icons.error_outline_rounded,
              'high' || 'medium' => Icons.warning_amber_rounded,
              _ => Icons.info_outline_rounded,
            },
            size: 21,
            color: isCritical ? palette.onBadge : color),
      ),
    );
  }
}

/// One thing waiting, with what it is about and the way to open it.
///
/// The number under the title is type-aware rather than generic, because
/// "48/100" and "4 hours left" mean entirely different things and a single
/// unlabelled figure would mean neither.
class InsightCardWidget extends StatelessWidget {
  final SellerInsightModel insight;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const InsightCardWidget({super.key, required this.insight, this.onTap, this.onDismiss});

  @override
  Widget build(BuildContext context) => LavkooCardWidget(
        padding: EdgeInsets.zero,
        child: InsightRowWidget(insight: insight, onTap: onTap, onDismiss: onDismiss),
      );
}

/// The same thing as a line of a pane that holds several.
class InsightRowWidget extends StatelessWidget {
  final SellerInsightModel insight;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const InsightRowWidget({super.key, required this.insight, this.onTap, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? detail = _detail(context);
    final bool isDismissible = insight.dismissible && onDismiss != null;

    return LavkooPressWidget(
      onTap: onTap,
      child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(14, 12, isDismissible ? 2 : 12, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SeverityMarkWidget(severity: insight.severity),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated(insight.title, context) ?? insight.title,
                style: LavkooType.label.copyWith(height: 1.4, color: palette.text)),
            if (insight.body?.isNotEmpty ?? false)
              Text(lavkooQuotesApart(insight.body!),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.note.copyWith(height: 1.5, color: palette.mutedText)),
            if (detail != null)
              Text(detail,
                  style: LavkooType.small.copyWith(height: 1.6, color: InsightSeverity.color(context, insight.severity))),
          ]),
        ),
        if (isDismissible)
          IconButton(
            onPressed: onDismiss,
            tooltip: getTranslated('dismiss', context),
            icon: Icon(Icons.close_rounded, size: 20, color: palette.mutedText),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Icon(Icons.chevron_right_rounded, size: 20, color: palette.mutedText),
          ),
      ]),
      ),
    );
  }

  /// The figure the insight carries, said in the words of its own type.
  ///
  /// Returns null rather than a placeholder when the type has no figure — an
  /// empty line is better than a number that means nothing.
  String? _detail(BuildContext context) {
    final double? metric = insight.metric;

    return switch (insight.type) {
      'ORDER_SLA' when metric != null && metric >= 0 =>
        '${metric.toStringAsFixed(metric < 10 ? 1 : 0)} ${getTranslated('hours_left', context) ?? ''}',
      'ORDER_SLA' when metric != null =>
        '${metric.abs().toStringAsFixed(metric.abs() < 10 ? 1 : 0)} ${getTranslated('hours_late', context) ?? ''}',
      'LISTING_QUALITY' when metric != null =>
        '${getTranslated('listing_score', context) ?? ''} ${metric.toStringAsFixed(0)}/100',
      'INVENTORY_RISK' when metric != null =>
        '${getTranslated('stock', context) ?? ''} ${metric.toStringAsFixed(0)}',
      _ => null,
    };
  }
}

/// The severity filter, with the open count on each.
///
/// A level with nothing open is still shown, greyed rather than hidden, so the
/// row does not reshuffle under the seller's thumb as insights resolve.
class InsightSeverityFilterWidget extends StatelessWidget {
  final String? selected;
  final Map<String, int> counts;
  final ValueChanged<String?> onChanged;

  const InsightSeverityFilterWidget({
    super.key,
    required this.selected,
    required this.counts,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => LavkooChoicesWidget<String>(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        choices: <String, String>{
          '': getTranslated('all', context)!,
          for (final String severity in InsightSeverity.order)
            severity: getTranslated('severity_$severity', context) ?? severity,
        },
        counts: <String, int>{
          '': counts['total'] ?? 0,
          for (final String severity in InsightSeverity.order) severity: counts[severity] ?? 0,
        },
        chosen: selected ?? '',
        onChosen: (String severity) => onChanged(severity.isEmpty ? null : severity),
      );
}
