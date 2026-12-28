import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/security_sheets.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/security_widgets.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Who can act as this shop, and what they have done with it.
///
/// Four parts of one page, because they are one question seen from four sides: the people, the
/// authorities those people hold, the keys standing in for systems rather than people, and the record
/// of what all of them did.
class SecurityScreen extends StatefulWidget {
  /// The part it opens on: people, roles, keys or log.
  final String part;
  const SecurityScreen({super.key, this.part = 'people'});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  late String _part = widget.part;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<SecurityController>(context, listen: false).load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SecurityController>(builder: (context, security, _) {
      final bool isWaiting = security.isLoading && security.access.isEmpty;

      // Shown the moment a credential is created and never again, because
      // there is no endpoint that returns it a second time.
      final String? credential = security.freshKey ?? security.freshSecret;

      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('security_centre', context)),
        bottomNavigationBar: isWaiting || security.refusalOf(_part) != null ? null : _foot(context, security),
        body: Column(children: [
          if (credential != null)
            FreshCredentialBanner(
              credential: credential,
              isKey: security.freshKey != null,
              onCopy: () => Clipboard.setData(ClipboardData(text: credential)),
              onDismiss: security.clearFreshCredentials,
            ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: LavkooChoicesWidget<String>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              choices: <String, String>{
                'people': getTranslated('people', context)!,
                'roles': getTranslated('roles', context)!,
                'keys': getTranslated('keys_and_webhooks', context)!,
                'log': getTranslated('activity_log', context)!,
              },
              chosen: _part,
              onChosen: (String part) => setState(() => _part = part),
            ),
          ),
          if (_part == 'log') _AuditFilters(security: security),
          Expanded(
            child: RefreshIndicator(
              onRefresh: security.load,
              child: ListView(
                key: ValueKey<String>(_part),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: isWaiting
                    ? const [LavkooBonesWidget(height: 84, count: 6, padding: EdgeInsets.zero)]
                    : security.refusalOf(_part) != null
                    ? <Widget>[
                        LavkooEmptyWidget(
                          scene: LavkooScene.lock,
                          title: security.refusalOf(_part)!,
                          action: OutlinedButton(onPressed: security.load, child: Text(getTranslated('retry', context)!)),
                        ),
                      ]
                    : switch (_part) {
                        'people' => _people(context, security),
                        'roles' => _roles(context, security),
                        'keys' => _integrations(context, security),
                        _ => _log(context, security),
                      },
              ),
            ),
          ),
        ]),
      );
    });
  }

  Widget? _foot(BuildContext context, SecurityController security) {
    Widget button(String name, VoidCallback onPressed, {bool isMain = true}) {
      final Text label =
          Text(getTranslated(name, context)!, maxLines: 1, overflow: TextOverflow.ellipsis);

      return isMain
          ? FilledButton(onPressed: onPressed, child: label)
          : OutlinedButton(onPressed: onPressed, child: label);
    }

    return switch (_part) {
      'people' => LavkooBottomBarWidget(children: [button('add_person', () => showStaffSheet(context, security))]),
      'roles' => LavkooBottomBarWidget(children: [button('add_role', () => showRoleSheet(context, security))]),
      'keys' => LavkooBottomBarWidget(isShareEven: true, children: [
          button('add_endpoint', () => showWebhookSheet(context, security), isMain: false),
          button('issue_key', () => showKeySheet(context, security)),
        ]),
      _ => null,
    };
  }

  /// Everybody who can act as the shop, once each: the owner, then the people the owner added.
  List<Widget> _people(BuildContext context, SecurityController security) {
    final Set<int> managed = <int>{for (final SellerStaffModel member in security.staff) member.id};

    return [
      LavkooSectionTitleWidget(
        title: getTranslated('who_can_act_as_this_shop', context)!,
        note: getTranslated('signed_in_means_a_live_session_right_now', context),
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
      ),
      for (final AccessHolderModel holder in security.access)
        if (holder.isOwner || !managed.contains(holder.id)) AccessHolderTile(holder: holder),
      if (security.staff.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.heart,
          title: getTranslated('nobody_else_yet', context)!,
          note: getTranslated('nobody_else_yet_note', context),
        ),
      for (final (int index, SellerStaffModel member) in security.staff.indexed)
        StaffTile(
          member: member,
          onEdit: () => showStaffSheet(context, security, member: member),
          onSignOut: member.signedIn ? () => security.signOutStaff(member.id) : null,
          onDelete: () => confirmThen(
            context,
            title: getTranslated('remove_person', context)!,
            note: getTranslated('remove_this_person_from_the_shop', context)!,
            action: () => security.deleteStaff(member.id),
          ),
        ).animateListEntrance(index),
    ];
  }

  List<Widget> _roles(BuildContext context, SecurityController security) => [
        _Lead(text: getTranslated('a_change_here_takes_effect_on_the_next_request', context)!),
        if (security.roles.isEmpty)
          LavkooEmptyWidget(
            scene: LavkooScene.pin,
            title: getTranslated('no_roles_yet', context)!,
            note: getTranslated('no_roles_yet_note', context),
          ),
        for (final (int index, SellerRoleModel role) in security.roles.indexed)
          RoleTile(
            role: role,
            onEdit: () => showRoleSheet(context, security, role: role),
            onDelete: () => confirmThen(
              context,
              title: getTranslated('delete_role', context)!,
              note: getTranslated('anybody_holding_this_role_keeps_their_account_and_loses_its_rights', context)!,
              action: () => security.deleteRole(role.id),
            ),
          ).animateListEntrance(index),
      ];

  List<Widget> _integrations(BuildContext context, SecurityController security) => [
        LavkooSectionTitleWidget(
          title: getTranslated('api_keys', context)!,
          note: getTranslated('a_key_is_shown_once_and_can_never_be_read_again', context),
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
        ),
        if (security.keys.isEmpty) EmptyNote(text: getTranslated('no_keys_yet', context)!),
        for (final ApiKeyModel key in security.keys)
          ApiKeyTile(
            apiKey: key,
            onRevoke: key.usable
                ? () => confirmThen(
                      context,
                      title: getTranslated('revoke_key', context)!,
                      note: getTranslated('anything_using_this_key_stops_working_immediately', context)!,
                      action: () => security.revokeKey(key.id),
                    )
                : null,
          ),
        LavkooSectionTitleWidget(
          title: getTranslated('webhooks', context)!,
          note: getTranslated('we_call_these_when_something_happens_in_your_shop', context),
          padding: const EdgeInsetsDirectional.only(start: 4, top: 14, bottom: 10),
        ),
        if (security.webhooks.isEmpty) EmptyNote(text: getTranslated('no_endpoints_yet', context)!),
        for (final WebhookModel webhook in security.webhooks)
          WebhookTile(
            webhook: webhook,
            onEdit: () => showWebhookSheet(context, security, webhook: webhook),
            onTest: () => security.testWebhook(webhook.id, webhook.events.isEmpty ? '' : webhook.events.first),
            onToggle: () => security.setWebhookStatus(webhook.id, webhook.isActive ? 'paused' : 'active'),
            onDelete: () => confirmThen(
              context,
              title: getTranslated('delete_endpoint', context)!,
              note: getTranslated('the_record_of_what_was_sent_stays', context)!,
              action: () => security.deleteWebhook(webhook.id),
            ),
            onDeliveries: () => security.showDeliveriesFor(webhook.id),
          ),
        if (security.deliveries.isNotEmpty) ...[
          LavkooSectionTitleWidget(
            title: getTranslated('recent_deliveries', context)!,
            padding: const EdgeInsetsDirectional.only(start: 4, top: 14, bottom: 10),
            trailing: TextButton(
              onPressed: () => security.showDeliveriesFor(null),
              child: Text(getTranslated('show_all', context)!),
            ),
          ),
          for (final WebhookDeliveryModel delivery in security.deliveries) DeliveryTile(delivery: delivery),
        ],
      ];

  List<Widget> _log(BuildContext context, SecurityController security) => [
        if (security.audit.isEmpty)
          LavkooEmptyWidget(
            scene: LavkooScene.hourglass,
            title: getTranslated('nothing_recorded_yet', context)!,
            note: getTranslated('nothing_recorded_yet_note', context),
          )
        else
          LavkooCardWidget(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              for (final AuditEntryModel entry in security.audit) AuditTile(entry: entry),
            ]),
          ),
      ];
}

/// The one line a part of the page opens with.
class _Lead extends StatelessWidget {
  final String text;
  const _Lead({required this.text});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
        child: Text(text,
            style: robotoRegular.copyWith(
                fontSize: 13.5, height: 1.5, color: LavkooPalette.of(context).mutedText)),
      );
}

class _AuditFilters extends StatelessWidget {
  final SecurityController security;
  const _AuditFilters({required this.security});

  /// The filters worth offering, which are the things a seller comes here asking about: who changed the
  /// team, what the rules did, where the money went.
  static const Map<String, String> _filters = {
    'all': '',
    'team': 'seller.staff',
    'rules': 'seller.automation',
    'keys': 'seller.api_key',
  };

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: LavkooChoicesWidget<String>(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        choices: <String, String>{
          for (final MapEntry<String, String> filter in _filters.entries)
            filter.value: getTranslated('audit_filter_${filter.key}', context) ?? filter.key,
        },
        chosen: security.auditFilter ?? '',
        onChosen: (String action) => security.filterAudit(action.isEmpty ? null : action),
      ),
      );
}
