import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_key_tag.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One phone that holds a key to the platform.
///
/// The session in use is lit and cannot be ended from here: that is signing out, which has its own button. Any other can be
/// ended, which signs that device out on its next request; while one is being ended, the others wait.
class PlatformSessionTile extends StatelessWidget {
  final PlatformSessionModel session;
  final bool isEnding;

  /// Null while a session is being ended, which leaves the button there and not pressable.
  final VoidCallback? onEnd;

  const PlatformSessionTile(
      {super.key, required this.session, this.isEnding = false, this.onEnd});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformKeyTag(
      isLit: session.isCurrent,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  LavkooNameText(session.deviceName,
                      style: LavkooType.words(16, FontWeight.w800, palette.text)
                          .copyWith(height: 1.4)),
                  if (session.isCurrent)
                    PlatformAdminTag(
                        label:
                            getTranslated('platform_admin_this_device', context)!,
                        color: palette.success),
                ]),
            const SizedBox(height: 8),
            for (final (String label, String value) in _facts(context))
              _line(palette, label, value),
            if (!session.isCurrent) ...<Widget>[
              const SizedBox(height: 10),
              _end(context, palette),
            ],
          ]),
    );
  }

  List<(String, String)> _facts(BuildContext context) => <(String, String)>[
        if (session.createdAt case final DateTime createdAt)
          (
            getTranslated('platform_admin_signed_in_at', context)!,
            PlatformAdminTexts.moment(createdAt)
          ),
        (
          getTranslated('platform_admin_last_used', context)!,
          switch (session.lastUsedAt) {
            final DateTime lastUsedAt => PlatformAdminTexts.moment(lastUsedAt),
            null => getTranslated('platform_admin_not_used_yet', context)!,
          }
        ),
        if (session.expiresAt case final DateTime expiresAt)
          (
            getTranslated('platform_admin_expires', context)!,
            PlatformAdminTexts.moment(expiresAt)
          ),
        if (session.mfaMethod case final PlatformAdminMfaMethod method)
          (
            getTranslated('platform_admin_second_factor', context)!,
            PlatformAdminTexts.mfaMethodName(context, method)
          ),
      ];

  Widget _line(LavkooPalette palette, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Wrap(spacing: 6, children: <Widget>[
          Text('$label:',
              style: LavkooType.note
                  .copyWith(height: 1.4, color: palette.mutedText)),
          Text(value,
              style: LavkooType.words(14, FontWeight.w600, palette.text)
                  .copyWith(height: 1.4)),
        ]),
      );

  Widget _end(BuildContext context, LavkooPalette palette) => isEnding
      ? const SizedBox(
          height: 44,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: LavkooBusyMarkWidget(size: 20),
          ),
        )
      : TextButton.icon(
          style: platformActionStyle(context, color: palette.error),
          onPressed: onEnd,
          icon: const Icon(Icons.block_rounded, size: 18),
          label: Text(getTranslated('platform_admin_end_session', context)!),
        );
}
