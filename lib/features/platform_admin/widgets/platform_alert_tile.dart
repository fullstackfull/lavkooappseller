import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One thing the platform noticed in a market.
///
/// It says what it is about in the viewer's language, by its code, and gives the
/// server's own sentence under it for the count. It opens what it counted, or the
/// market it is about, when there is one to open.
class PlatformAlertTile extends StatelessWidget {
  final PlatformAlertModel alert;

  /// Null when the alert cannot be opened: no link the app can route, or a market
  /// this viewer may not see.
  final VoidCallback? onOpen;

  /// Whether opening it leads to its market and to nothing nearer.
  final bool opensItsMarket;

  /// Whether what is behind THIS alert is being asked for.
  final bool isOpening;

  /// Null when this operator may not record having seen an alert: the capability
  /// or the class is missing, or one is already in flight (L2-3).
  final VoidCallback? onAcknowledge;

  /// Whether the acknowledgement of THIS alert is in flight.
  final bool isAcknowledging;

  const PlatformAlertTile({
    super.key,
    required this.alert,
    this.onOpen,
    this.opensItsMarket = true,
    this.isOpening = false,
    this.onAcknowledge,
    this.isAcknowledging = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = PlatformSeverityStyle.color(context, alert.severity);

    return Semantics(
      button: onOpen != null,
      hint: onOpen == null
          ? null
          : getTranslated(
              opensItsMarket ? 'platform_admin_open_market' : 'platform_admin_open_what_it_counted', context),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(LavkooShape.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(LavkooShape.card),
          onTap: onOpen,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LavkooShape.card),
              border: Border.all(color: color.withValues(alpha: .35)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              LavkooUrgencyMark(PlatformSeverityStyle.urgency(alert.severity), icon: PlatformSeverityStyle.icon(alert.severity)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    PlatformAdminTexts.alertTitle(context, alert.code),
                    style: robotoBold.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    PlatformAdminTexts.alertMessage(context, alert.code, alert.count, alert.message),
                    style:
                        robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Wrap(
                      spacing: Dimensions.paddingSizeExtraSmall,
                      runSpacing: Dimensions.paddingSizeExtraSmall,
                      children: [
                        PlatformAdminTag(label: PlatformAdminTexts.severity(context, alert.severity), color: color),
                        PlatformAdminTag(label: PlatformAdminTexts.marketName(context, alert.market), color: Theme.of(context).hintColor),
                        // Who last said they had seen this, if anybody. The alert is STILL HERE at the
                        // severity above: acknowledging silences nothing (L2-3).
                        if (alert.acknowledged != null)
                          PlatformAdminTag(label: _acknowledgement(context), color: Theme.of(context).primaryColor),
                      ]),
                  if (alert.acknowledged?.note != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      alert.acknowledged!.note!,
                      style: robotoRegular.copyWith(
                          fontSize: 13.5, color: Theme.of(context).hintColor),
                    ),
                  ],
                  if (onAcknowledge != null || isAcknowledging) ...[
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: isAcknowledging
                          ? const Padding(
                              padding: EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                              child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                            )
                          : TextButton.icon(
                              style: platformActionStyle(context),
                              onPressed: onAcknowledge,
                              icon: const Icon(Icons.visibility_outlined, size: 18),
                              label: Text(getTranslated(
                                  alert.acknowledged == null
                                      ? 'platform_admin_acknowledge_alert'
                                      : 'platform_admin_acknowledge_alert_again',
                                  context)!),
                            ),
                    ),
                  ],
                ]),
              ),
              if (isOpening)
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              else if (onOpen != null)
                Icon(Icons.chevron_right, color: Theme.of(context).hintColor),
            ]),
          ),
        ),
      ),
    );
  }

  /// "Seen by #4 · 16 Nov 2026, 11:00", or without the moment where the server sent none.
  String _acknowledgement(BuildContext context) {
    final String seen = '${getTranslated('platform_admin_alert_acknowledged_by', context)!} #${alert.acknowledged!.by}';
    final DateTime? at = alert.acknowledged!.at;

    return at == null ? seen : '$seen · ${PlatformAdminTexts.moment(at)}';
  }
}
