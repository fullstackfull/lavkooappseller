import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/helper/insight_words.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How bad, in one place: the same four levels are read on the home, in the list and on the lamps.
class InsightSeverity {
  static const List<String> order = <String>[
    'critical',
    'high',
    'medium',
    'low'
  ];

  static LavkooUrgency urgency(String severity) => switch (severity) {
        'critical' => LavkooUrgency.now,
        'high' => LavkooUrgency.soon,
        'medium' => LavkooUrgency.later,
        _ => LavkooUrgency.known,
      };

  static Color color(BuildContext context, String severity) =>
      urgency(severity).inkOf(LavkooPalette.of(context));
}

/// How pressing something is, with the picture of what it is about. Its name is there for whoever hears
/// the page.
class SeverityMarkWidget extends StatelessWidget {
  const SeverityMarkWidget(
      {super.key, required this.severity, this.type, this.size = 40});

  final String severity;
  final String? type;
  final double size;

  @override
  Widget build(BuildContext context) => LavkooUrgencyMark(
        InsightSeverity.urgency(severity),
        icon: _picture,
        size: size,
        label: getTranslated('severity_$severity', context) ?? severity,
      );

  IconData? get _picture => switch (type) {
        'ORDER_SLA' => Icons.timer_outlined,
        'ORDER_STUCK' => Icons.hourglass_empty_rounded,
        'RETURNS_RISK' => Icons.assignment_return_outlined,
        'INVENTORY_RISK' || 'INVENTORY_STALE' => Icons.inventory_2_outlined,
        'LISTING_QUALITY' => Icons.edit_note_rounded,
        'BRAND_COMPLIANCE' => Icons.verified_outlined,
        'FINANCE_INTEGRITY' => Icons.receipt_long_outlined,
        _ => null,
      };
}

/// One thing that waits: what it is, how it stands and what it is worth.
class InsightRowWidget extends StatelessWidget {
  const InsightRowWidget(
      {super.key,
      required this.insight,
      this.isNamed = true,
      this.onTap,
      this.onDismiss});

  final SellerInsightModel insight;

  /// Whether it says what is the matter: a leaf of equal lines has said it over them.
  final bool isNamed;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final InsightWords words = InsightWords(
        type: insight.type,
        body: insight.body,
        facts: insight.actionParams,
        metric: insight.metric);
    final String about = words.about(context);
    final String? state = words.state(context);
    final bool isSentence = about == lavkooQuotesApart(insight.body ?? '');

    return LavkooPressWidget(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(isNamed ? 14 : 0, 10, 0, 10),
          child: Row(children: <Widget>[
            if (isNamed) ...<Widget>[
              SeverityMarkWidget(severity: insight.severity, type: insight.type),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: <Widget>[
                  if (isNamed)
                    Text(getTranslated(insight.title, context) ?? insight.title,
                        style: LavkooType.label
                            .copyWith(height: 1.4, color: palette.text)),
                  if (about.isNotEmpty)
                    Text(lavkooApart(about),
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: (isNamed || isSentence
                                ? LavkooType.note
                                : LavkooType.label)
                            .copyWith(
                                height: 1.45,
                                color: isNamed
                                    ? palette.secondText
                                    : palette.text)),
                  if (state != null)
                    Text(state,
                        style: LavkooType.note.copyWith(
                            fontSize: 13.5,
                            height: 1.5,
                            color: InsightSeverity.color(
                                context, insight.severity))),
                ],
              ),
            ),
            if (_worth(context) case final String worth) ...<Widget>[
              const SizedBox(width: 10),
              LavkooFigureText(worth,
                  size: 17, weight: 450, color: palette.text),
            ],
            _end(context, palette),
          ]),
        ),
      ),
    );
  }

  Widget _end(BuildContext context, LavkooPalette palette) => SizedBox(
        width: 44,
        child: onDismiss == null
            ? Icon(Icons.chevron_right_rounded,
                size: 20, color: palette.mutedText)
            : IconButton(
                onPressed: onDismiss,
                tooltip: getTranslated('hide_this', context),
                icon: Icon(Icons.close_rounded,
                    size: 19, color: palette.mutedText)),
      );

  /// What the order or the goods are worth, only in the currency the server names.
  String? _worth(BuildContext context) {
    final double? worth = insight.impact;
    final String? currency = insight.impactCurrency;
    if (worth == null || worth <= 0 || currency == null) return null;
    return PriceConverter.amountOfBalance(context, worth, <String>[currency]);
  }
}
