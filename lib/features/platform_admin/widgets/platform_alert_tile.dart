import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_lantern.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_name.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One alert under its lantern: what is wrong and how many it counted, where, who has seen it, and the way to it.
///
/// Having seen an alert puts nothing out: the lantern burns as before, and the note of who looked stands beside it.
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

  static const double _lantern = 52;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isPressing =
        PlatformSeverityStyle.urgency(alert.severity) == LavkooUrgency.now;

    return Semantics(
      button: onOpen != null,
      hint: onOpen == null
          ? null
          : getTranslated(
              opensItsMarket
                  ? 'platform_admin_open_market'
                  : 'platform_admin_open_what_it_counted',
              context),
      child: LavkooPaneWidget(
        padding: EdgeInsets.zero,
        isClipped: true,
        onTap: onOpen,
        edge: isPressing ? palette.accent : null,
        child: Stack(children: <Widget>[
          PositionedDirectional(
              start: 14,
              top: 0,
              child: PlatformLantern.of(alert.severity,
                  height: _lantern, wire: 12)),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _lantern + 26),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  14 + _lantern * .8 + 14, 14, 12, 14),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _words(context, palette, isPressing)),
                    const SizedBox(width: 8),
                    if (isOpening)
                      const LavkooBusyMarkWidget(size: 20)
                    else if (onOpen != null)
                      Icon(Icons.chevron_right, color: palette.mutedText),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _words(BuildContext context, LavkooPalette palette, bool isPressing) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(PlatformAdminTexts.alertTitle(context, alert.code),
            style: LavkooType.words(
                    isPressing ? 17 : 15.5, FontWeight.w800, palette.text)
                .copyWith(height: 1.35)),
        const SizedBox(height: 3),
        Text(
            PlatformAdminTexts.alertMessage(
                context, alert.code, alert.count, alert.message),
            style: LavkooType.note
                .copyWith(height: 1.5, color: palette.secondText)),
        const SizedBox(height: 9),
        Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PlatformMarketNameWidget(alert.market),
              Text(PlatformAdminTexts.severity(context, alert.severity),
                  style: LavkooType.small.copyWith(
                      height: 1.4,
                      color: PlatformSeverityStyle.color(
                          context, alert.severity))),
            ]),
        if (alert.acknowledged != null) _seen(context, palette),
        if (onAcknowledge != null || isAcknowledging)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: isAcknowledging
                ? const SizedBox(
                    height: 44,
                    width: 44,
                    child: Center(child: LavkooBusyMarkWidget(size: 22)))
                : _seeIt(context),
          ),
      ]);

  /// Who last said they had seen it, and what they wrote. The alert itself is still raised.
  Widget _seen(BuildContext context, LavkooPalette palette) {
    final PlatformAlertAcknowledgementModel seen = alert.acknowledged!;
    final TextStyle style =
        LavkooType.note.copyWith(height: 1.5, color: palette.secondText);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsetsDirectional.only(start: 12),
      decoration: BoxDecoration(
        border: BorderDirectional(
            start: BorderSide(color: palette.accent, width: 2)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
                listed(context, <String?>[
                  '${getTranslated('platform_admin_alert_acknowledged_by', context)!} #${seen.by}',
                  if (seen.at != null) PlatformAdminTexts.moment(seen.at!),
                ]),
                style: style.copyWith(fontWeight: FontWeight.w700)),
            if (seen.note != null)
              LavkooNameText(seen.note!, style: style),
          ]),
    );
  }

  Widget _seeIt(BuildContext context) => TextButton.icon(
        style: platformActionStyle(context),
        onPressed: onAcknowledge,
        icon: const Icon(Icons.visibility_outlined, size: 18),
        label: Text(getTranslated(
            alert.acknowledged == null
                ? 'platform_admin_acknowledge_alert'
                : 'platform_admin_acknowledge_alert_again',
            context)!),
      );
}
