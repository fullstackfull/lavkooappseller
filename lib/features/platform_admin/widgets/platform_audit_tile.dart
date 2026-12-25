import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One line of what the platform admin API did, and who asked.
///
/// What it shows is what the server wrote and the app can say without guessing:
/// the action, when, who, the market it was about, the status it was answered
/// with, the name of the device that signed in, and the address and the program
/// the request came from.
class PlatformAuditTile extends StatelessWidget {
  final PlatformAuditLine line;

  /// The signed-in admin's id, to tell their own lines from another admin's.
  final int? me;

  const PlatformAuditTile({super.key, required this.line, required this.me});

  @override
  Widget build(BuildContext context) {
    final DateTime? createdAt = line.createdAt;
    final String? market = line.market;
    final int? status = line.statusCode;
    final String? device = line.deviceName;
    final String? ip = line.ip;
    final String? userAgent = line.userAgent;
    final List<String> origin = <String>[if (ip != null) ip, if (userAgent != null) userAgent];

    return PlatformRowWidget(
      title: PlatformAdminTexts.auditAction(context, line.action),
      facts: [
        [
          if (createdAt != null) PlatformAdminTexts.moment(createdAt),
          PlatformAdminTexts.auditActor(context, line, me: me),
        ].join(' · '),
      ],
      below: [
        if (market != null || status != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              if (market != null)
                PlatformAdminTag(
                    label: PlatformAdminTexts.marketName(context, market), color: Theme.of(context).primaryColor),
              if (status != null)
                PlatformAdminTag(
                    label: '${getTranslated('platform_admin_audit_status', context)!} $status',
                    color: _statusColor(context, status)),
            ]),
          ),
        if (device != null) _detail(context, '${getTranslated('platform_admin_audit_device', context)!}: $device'),
        if (origin.isNotEmpty) _detail(context, origin.join(' · ')),
      ],
    );
  }

  /// A refusal is told from an answer by its colour and by the number beside it.
  Color _statusColor(BuildContext context, int status) =>
      status >= 400 ? Theme.of(context).colorScheme.error : LavkooPalette.of(context).success;

  Widget _detail(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(text,
            style: robotoRegular.copyWith(fontSize: 12.5, color: Theme.of(context).hintColor)),
      );
}
