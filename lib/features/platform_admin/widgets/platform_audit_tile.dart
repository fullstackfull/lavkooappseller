import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_name.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One line of what the platform admin API did, and who asked, beside the road of its day.
///
/// What it shows is what the server wrote and the app can say without guessing: the action, when, who, the market it was
/// about, whether it was answered or refused, the name of the device that signed in, and the address and the program the request
/// came from.
class PlatformAuditTile extends StatelessWidget {
  final PlatformAuditLine line;

  /// The signed-in admin's id, to tell their own lines from another admin's.
  final int? me;
  final bool isLastOfItsDay;

  const PlatformAuditTile(
      {super.key,
      required this.line,
      required this.me,
      this.isLastOfItsDay = false});

  bool get _isRefused => (line.statusCode ?? 0) >= 400;

  /// Most lines only say that somebody looked at something, and step back behind the ones that changed something.
  bool get _isALook =>
      line.action.endsWith('.view') || line.action.endsWith('.list');

  IconData get _icon => _isRefused
      ? Icons.block_rounded
      : _isALook
          ? Icons.visibility_outlined
          : line.action.startsWith(RegExp('auth|session|mfa'))
              ? Icons.key_outlined
              : Icons.edit_outlined;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? createdAt = line.createdAt?.toLocal();
    final TextStyle about =
        LavkooType.note.copyWith(height: 1.5, color: palette.mutedText);

    return LavkooWaysideWidget(
      markSize: 34,
      on: isLastOfItsDay ? LavkooRoadOn.ends : LavkooRoadOn.travelled,
      mark: PlatformAdminEmblem(
          icon: _icon,
          size: 34,
          color: _isRefused
              ? palette.error
              : _isALook
                  ? palette.mutedText
                  : palette.accent),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(PlatformAdminTexts.auditAction(context, line.action),
                        style: LavkooType.words(
                                15,
                                _isALook && !_isRefused
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                palette.text)
                            .copyWith(height: 1.4)),
                  ),
                  if (createdAt != null) ...<Widget>[
                    const SizedBox(width: 10),
                    Text(DayNames.hour(context, createdAt), style: about),
                  ],
                ]),
            const SizedBox(height: 2),
            Wrap(
                spacing: 12,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(PlatformAdminTexts.auditActor(context, line, me: me),
                      style: about.copyWith(color: palette.secondText)),
                  if (line.market case final String market)
                    PlatformMarketNameWidget(market, style: about),
                  if (line.statusCode case final int status)
                    Text(
                        _isRefused
                            ? '${getTranslated('platform_admin_audit_refused', context)!}: $status'
                            : getTranslated(
                                'platform_admin_audit_answered', context)!,
                        style: about.copyWith(
                            fontWeight: _isRefused ? FontWeight.w800 : null,
                            color: _isRefused ? palette.error : null)),
                ]),
            if (line.deviceName case final String device)
              Text(
                  '${getTranslated('platform_admin_audit_device', context)!}: $device',
                  style: about),
            if (line.ip != null || line.userAgent != null)
              Wrap(spacing: 12, children: <Widget>[
                for (final String from in <String?>[line.ip, line.userAgent]
                    .nonNulls)
                  Text(from,
                      textDirection: TextDirection.ltr,
                      style: LavkooType.axis
                          .copyWith(height: 1.6, color: palette.mutedText)),
              ]),
          ]),
    );
  }
}
