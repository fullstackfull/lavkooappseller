import 'package:flutter/material.dart';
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
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: InkWell(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          onTap: onOpen,
          child: Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              border: Border.all(color: color.withValues(alpha: .25)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(PlatformSeverityStyle.icon(alert.severity), color: color, size: Dimensions.iconSizeDefault),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    PlatformAdminTexts.alertTitle(context, alert.code),
                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alert.message,
                    style:
                        robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Wrap(
                      spacing: Dimensions.paddingSizeExtraSmall,
                      runSpacing: Dimensions.paddingSizeExtraSmall,
                      children: [
                        _tag(PlatformAdminTexts.severity(context, alert.severity), color),
                        _tag(PlatformAdminTexts.marketName(context, alert.market), Theme.of(context).hintColor),
                        // Who last said they had seen this, if anybody. The alert is STILL HERE at the
                        // severity above: acknowledging silences nothing (L2-3).
                        if (alert.acknowledged != null)
                          _tag(_acknowledgement(context), Theme.of(context).primaryColor),
                      ]),
                  if (alert.acknowledged?.note != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      alert.acknowledged!.note!,
                      style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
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
                              onPressed: onAcknowledge,
                              icon: const Icon(Icons.visibility_outlined, size: Dimensions.fontSizeDefault),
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

  Widget _tag(String label, Color color) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeOrder),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(Dimensions.radiusPill)),
        child: Text(label, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: color)),
      );
}
