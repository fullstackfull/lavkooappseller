import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The one moment a credential exists.
///
/// Loud on purpose. A seller who closes this without copying has to issue a new
/// key, and telling them that afterwards would be too late.
class FreshCredentialBanner extends StatelessWidget {
  final String credential;
  final bool isKey;
  final VoidCallback onCopy;
  final VoidCallback onDismiss;

  const FreshCredentialBanner({
    super.key,
    required this.credential,
    required this.isKey,
    required this.onCopy,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNoticeWidget(
      icon: Icons.key_rounded,
      title: getTranslated(isKey ? 'copy_this_key_now' : 'copy_this_secret_now', context),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      action: Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(getTranslated('copy', context)!),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton(onPressed: onDismiss, child: Text(getTranslated('i_have_saved_it', context)!)),
        ),
      ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(getTranslated('it_is_not_shown_again', context)!),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: SelectableText(credential, style: robotoBold.copyWith(fontSize: 14, color: palette.text)),
        ),
        const SizedBox(height: 4),
      ]),
    );
  }
}

/// What a list says while there is nothing in it, beside another list that has something.
class EmptyNote extends StatelessWidget {
  final String text;
  const EmptyNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) => LavkooCardWidget(
        margin: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: robotoRegular.copyWith(
                fontSize: 14, height: 1.5, color: LavkooPalette.of(context).mutedText)),
      );
}

/// A name, what stands under it, how it is doing, and what can be done with it.
class _Entry extends StatelessWidget {
  final IconData icon;
  final String name;
  final String? note;

  /// Whether the note is an address or a key, which is written from left to right in every language.
  final bool isCode;
  final Widget pill;
  final List<LavkooAction> actions;
  final List<Widget> lines;

  const _Entry({
    required this.icon,
    required this.name,
    required this.pill,
    this.note,
    this.isCode = false,
    this.actions = const <LavkooAction>[],
    this.lines = const <Widget>[],
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsetsDirectional.fromSTEB(14, 12, actions.isEmpty ? 14 : 2, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Icon(icon, size: 21, color: palette.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
              ),
              const SizedBox(width: 8),
              pill,
            ]),
            if (note?.isNotEmpty ?? false)
              Text(note!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: isCode ? TextDirection.ltr : null,
                  style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
            ...lines,
          ]),
        ),
        if (actions.isNotEmpty) LavkooMoreWidget(actions: actions),
      ]),
    );
  }
}

/// A line under a name, in the words of the reader.
class _Line extends StatelessWidget {
  final String text;
  final Color? color;
  const _Line(this.text, {this.color});

  @override
  Widget build(BuildContext context) => Text(text,
      style: robotoRegular.copyWith(
          fontSize: 13, height: 1.6, color: color ?? LavkooPalette.of(context).mutedText));
}

/// The rights, the scopes or the events something carries, each by its name.
class _Names extends StatelessWidget {
  final List<String> names;
  const _Names(this.names);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 6, runSpacing: 6, children: [
        for (final String name in names)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(LavkooShape.button),
            ),
            child: Text(getTranslated(name, context) ?? name,
                style: robotoRegular.copyWith(fontSize: 12.5, color: palette.text)),
          ),
      ]),
    );
  }
}

class AccessHolderTile extends StatelessWidget {
  final AccessHolderModel holder;
  const AccessHolderTile({super.key, required this.holder});

  @override
  Widget build(BuildContext context) => _Entry(
        icon: holder.isOwner ? Icons.verified_user_outlined : Icons.person_outline_rounded,
        name: holder.name ?? '',
        note: holder.isOwner ? getTranslated('owner', context) : holder.role ?? getTranslated('no_role', context),
        pill: _signedIn(context, holder.signedIn),
      );
}

Widget _signedIn(BuildContext context, bool isSignedIn) {
  final LavkooPalette palette = LavkooPalette.of(context);

  return LavkooPillWidget(
    text: getTranslated(isSignedIn ? 'signed_in' : 'not_signed_in', context)!,
    color: isSignedIn ? palette.success : palette.mutedText,
  );
}

class StaffTile extends StatelessWidget {
  final SellerStaffModel member;
  final VoidCallback onEdit;
  final VoidCallback? onSignOut;
  final VoidCallback onDelete;

  const StaffTile({
    super.key,
    required this.member,
    required this.onEdit,
    required this.onDelete,
    this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return _Entry(
      icon: Icons.person_outline_rounded,
      name: member.name,
      note: member.role ?? getTranslated('no_role', context),
      pill: member.isActive
          ? _signedIn(context, member.signedIn)
          : LavkooPillWidget(text: getTranslated('switched_off', context)!, color: palette.error),
      lines: [_Line(member.email)],
      actions: [
        LavkooAction(icon: Icons.edit_outlined, name: getTranslated('edit', context)!, onTap: onEdit),
        if (onSignOut != null)
          LavkooAction(
              icon: Icons.logout_rounded, name: getTranslated('sign_out_everywhere', context)!, onTap: onSignOut!),
        LavkooAction(
            icon: Icons.person_remove_outlined,
            name: getTranslated('remove_person', context)!,
            onTap: onDelete,
            isDanger: true),
      ],
    );
  }
}

class RoleTile extends StatelessWidget {
  final SellerRoleModel role;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const RoleTile({super.key, required this.role, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) => _Entry(
        icon: Icons.badge_outlined,
        name: role.name,
        pill: LavkooPillWidget(
          text: '${getTranslated('people', context)}: ${role.staffCount}',
          color: LavkooPalette.of(context).mutedText,
        ),
        lines: [
          if (role.permissions.isEmpty)
            _Line(getTranslated('can_sign_in_and_do_nothing', context)!)
          else
            _Names(role.permissions),
        ],
        actions: [
          LavkooAction(icon: Icons.edit_outlined, name: getTranslated('edit', context)!, onTap: onEdit),
          LavkooAction(
              icon: Icons.delete_outline_rounded,
              name: getTranslated('delete', context)!,
              onTap: onDelete,
              isDanger: true),
        ],
      );
}

class ApiKeyTile extends StatelessWidget {
  final ApiKeyModel apiKey;
  final VoidCallback? onRevoke;
  const ApiKeyTile({super.key, required this.apiKey, this.onRevoke});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return _Entry(
      icon: Icons.key_rounded,
      name: apiKey.name,
      note: 'sk_seller_${apiKey.prefix}…',
      isCode: true,
      pill: LavkooPillWidget(
        text: getTranslated(apiKey.usable ? 'active' : 'revoked', context)!,
        color: apiKey.usable ? palette.success : palette.error,
      ),
      lines: [
        // "Never used" is a fact worth showing plainly: it is usually the answer to "can I revoke this?".
        _Line(apiKey.neverUsed
            ? getTranslated('never_used', context)!
            : '${getTranslated('last_used', context)} ${DayNames.dayAndHour(context, apiKey.lastUsedAt)}'),
        if (apiKey.scopes.isEmpty)
          _Line(getTranslated('can_read_nothing', context)!)
        else
          _Names(apiKey.scopes),
      ],
      actions: [
        if (onRevoke != null)
          LavkooAction(
              icon: Icons.block_rounded, name: getTranslated('revoke', context)!, onTap: onRevoke!, isDanger: true),
      ],
    );
  }
}

class WebhookTile extends StatelessWidget {
  final WebhookModel webhook;
  final VoidCallback onEdit;
  final VoidCallback onTest;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onDeliveries;

  const WebhookTile({
    super.key,
    required this.webhook,
    required this.onEdit,
    required this.onTest,
    required this.onToggle,
    required this.onDelete,
    required this.onDeliveries,
  });

  @override
  Widget build(BuildContext context) => _Entry(
        icon: Icons.webhook_rounded,
        name: webhook.name,
        note: webhook.url,
        isCode: true,
        pill: LavkooPillWidget(
            text: getTranslated(webhook.status, context) ?? webhook.status, color: _tone(context)),
        lines: [
          _Line(_health(context)),
          _Names(webhook.events),
        ],
        actions: [
          LavkooAction(icon: Icons.edit_outlined, name: getTranslated('edit', context)!, onTap: onEdit),
          LavkooAction(icon: Icons.send_outlined, name: getTranslated('send_test', context)!, onTap: onTest),
          LavkooAction(
              icon: webhook.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
              name: getTranslated(webhook.isActive ? 'pause' : 'resume', context)!,
              onTap: onToggle),
          LavkooAction(icon: Icons.history_rounded, name: getTranslated('deliveries', context)!, onTap: onDeliveries),
          LavkooAction(
              icon: Icons.delete_outline_rounded,
              name: getTranslated('delete', context)!,
              onTap: onDelete,
              isDanger: true),
        ],
      );

  /// An endpoint nothing has been sent to says so, rather than showing a green
  /// tick it has not earned.
  String _health(BuildContext context) {
    if (webhook.isDisabled) return getTranslated(webhook.disabledReason ?? 'webhook_disabled', context) ?? '';
    if (webhook.neverCalled) return getTranslated('nothing_has_been_sent_to_this_yet', context)!;
    if (webhook.consecutiveFailures > 0) {
      return '${getTranslated('failing_since', context)} ${DayNames.dayAndHour(context, webhook.lastFailureAt)}'
          ' (${webhook.consecutiveFailures})';
    }

    return '${getTranslated('last_delivered', context)} ${DayNames.dayAndHour(context, webhook.lastSuccessAt)}';
  }

  Color _tone(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    if (webhook.isDisabled) return palette.error;
    if (!webhook.isActive) return palette.mutedText;

    return webhook.consecutiveFailures > 0 ? palette.warning : palette.success;
  }
}

class DeliveryTile extends StatelessWidget {
  final WebhookDeliveryModel delivery;
  const DeliveryTile({super.key, required this.delivery});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return _Entry(
      icon: delivery.delivered ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
      name: getTranslated(delivery.event, context) ?? delivery.event,
      note: '${DayNames.dayAndHour(context, delivery.createdAt)} · '
          '${getTranslated('attempts', context)} ${delivery.attempts}',
      pill: LavkooPillWidget(
        text: delivery.responseCode?.toString() ?? getTranslated('no_answer', context)!,
        color: delivery.delivered ? palette.success : palette.error,
      ),
      lines: [
        if (delivery.error?.isNotEmpty ?? false) _Line(delivery.error!, color: palette.error),
        if (delivery.responseBody?.isNotEmpty ?? false)
          Text(delivery.responseBody!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.text)),
        if (delivery.nextAttemptAt != null)
          _Line('${getTranslated('next_attempt', context)} ${DayNames.moment(context, delivery.nextAttemptAt)}'),
      ],
    );
  }
}

/// One thing that was done, and who did it.
class AuditTile extends StatelessWidget {
  final AuditEntryModel entry;
  const AuditTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(top: 9),
          decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated(entry.action, context) ?? entry.action,
                style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
            Text(
                [
                  if (entry.actorName?.isNotEmpty ?? false) entry.actorName!,
                  if (entry.createdAt?.isNotEmpty ?? false) DayNames.dayAndHour(context, entry.createdAt),
                ].join(' · '),
                style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
          ]),
        ),
      ]),
    );
  }
}
