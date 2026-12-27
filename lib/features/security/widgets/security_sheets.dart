import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Asks before something that cannot be taken back.
Future<void> confirmThen(BuildContext context,
        {required String title,
        required String note,
        required Future<bool> Function() action}) =>
    LavkooAskWidget.show(context,
        title: title,
        note: note,
        action: getTranslated('confirm', context)!,
        onYes: action);

Future<void> showRoleSheet(BuildContext context, SecurityController security,
    {SellerRoleModel? role}) {
  final TextEditingController name =
      TextEditingController(text: role?.name ?? '');
  final Set<String> chosen = {...?role?.permissions};

  return _sheet(
    context,
    title: getTranslated(role == null ? 'add_role' : 'edit_role', context)!,
    save: 'save',
    onSave: () => security.saveRole(
        id: role?.id, name: name.text.trim(), permissions: chosen.toList()),
    builder: (context, setState) => [
      _TextLine(name: 'role_name', controller: name),
      // Grouped as the server groups them, so the form never falls behind the
      // permissions the platform actually has.
      for (final MapEntry<String, List<String>> group
          in security.permissionGroups.entries)
        LavkooFieldWidget(
          name: getTranslated(group.key, context) ?? group.key,
          child: _Picks(
              all: group.value,
              chosen: chosen,
              onChanged: () => setState(() {})),
        ),
    ],
  );
}

Future<void> showStaffSheet(BuildContext context, SecurityController security,
    {SellerStaffModel? member}) {
  final TextEditingController name =
      TextEditingController(text: member?.name ?? '');
  final TextEditingController email =
      TextEditingController(text: member?.email ?? '');
  final TextEditingController password = TextEditingController();
  int? roleId = member?.roleId;
  String status = member?.status ?? 'active';

  return _sheet(
    context,
    title:
        getTranslated(member == null ? 'add_person' : 'edit_person', context)!,
    save: 'save',
    onSave: () => security.saveStaff(
      id: member?.id,
      name: name.text.trim(),
      email: email.text.trim(),
      password: password.text,
      roleId: roleId,
      status: status,
    ),
    builder: (context, setState) => [
      _TextLine(name: 'name', controller: name),
      if (member == null)
        _TextLine(
            name: 'email', controller: email, type: TextInputType.emailAddress),
      _TextLine(
          name: member == null ? 'password' : 'new_password_optional',
          controller: password,
          isHidden: true),
      LavkooFieldWidget(
        name: getTranslated('role', context)!,
        child: LavkooListFieldWidget<int?>(
          choices: <int?, String>{
            null: getTranslated('no_role', context)!,
            for (final SellerRoleModel role in security.roles)
              role.id: role.name,
          },
          chosen: roleId,
          onChosen: (int? value) => setState(() => roleId = value),
        ),
      ),
      if (member != null)
        LavkooSwitchRowWidget(
          icon: Icons.power_settings_new_rounded,
          title: getTranslated('active', context)!,
          note: getTranslated(
              'switching_this_off_ends_their_session_now', context),
          value: status == 'active',
          onChanged: (bool on) =>
              setState(() => status = on ? 'active' : 'inactive'),
        ),
    ],
  );
}

Future<void> showKeySheet(BuildContext context, SecurityController security) {
  final TextEditingController name = TextEditingController();
  final Set<String> chosen = <String>{};

  return _sheet(
    context,
    title: getTranslated('issue_key', context)!,
    save: 'create',
    onSave: () =>
        security.issueKey(name: name.text.trim(), scopes: chosen.toList()),
    builder: (context, setState) => [
      _TextLine(name: 'what_is_this_key_for', controller: name),
      LavkooFieldWidget(
        name: getTranslated('give_it_only_what_it_needs', context)!,
        margin: EdgeInsets.zero,
        // Only what the person issuing it actually holds — the server narrows it
        // too, and offering more here would only produce a key that quietly
        // lacks half of what was ticked.
        child: _Picks(
            all: security.grantableScopes,
            chosen: chosen,
            onChanged: () => setState(() {})),
      ),
    ],
  );
}

Future<void> showWebhookSheet(BuildContext context, SecurityController security,
    {WebhookModel? webhook}) {
  final TextEditingController name =
      TextEditingController(text: webhook?.name ?? '');
  final TextEditingController url =
      TextEditingController(text: webhook?.url ?? '');
  final Set<String> chosen = {...?webhook?.events};

  return _sheet(
    context,
    title: getTranslated(
        webhook == null ? 'add_endpoint' : 'edit_endpoint', context)!,
    save: 'save',
    onSave: () => security.saveWebhook(
      id: webhook?.id,
      name: name.text.trim(),
      url: url.text.trim(),
      events: chosen.toList(),
    ),
    builder: (context, setState) => [
      _TextLine(name: 'name', controller: name),
      _TextLine(
          name: 'endpoint_address',
          controller: url,
          type: TextInputType.url,
          hint: 'https://…'),
      LavkooFieldWidget(
        name: getTranslated('tell_it_when', context)!,
        margin: EdgeInsets.zero,
        child: _Picks(
            all: security.events,
            chosen: chosen,
            onChanged: () => setState(() {})),
      ),
    ],
  );
}

class _TextLine extends StatelessWidget {
  final String name;
  final TextEditingController controller;
  final TextInputType? type;
  final String? hint;
  final bool isHidden;
  const _TextLine(
      {required this.name,
      required this.controller,
      this.type,
      this.hint,
      this.isHidden = false});

  @override
  Widget build(BuildContext context) => LavkooFieldWidget(
        name: getTranslated(name, context)!,
        child: TextField(
          controller: controller,
          keyboardType: type,
          obscureText: isHidden,
          textDirection: type == null ? null : TextDirection.ltr,
          decoration: InputDecoration(
              hintText: hint, hintTextDirection: TextDirection.ltr),
        ),
      );
}

/// Any number of a few names, each of them on or off.
class _Picks extends StatelessWidget {
  final List<String> all;
  final Set<String> chosen;
  final VoidCallback onChanged;
  const _Picks(
      {required this.all, required this.chosen, required this.onChanged});

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 2, children: [
        for (final String name in all)
          FilterChip(
            label: Text(getTranslated(name, context) ?? name),
            selected: chosen.contains(name),
            onSelected: (bool on) {
              on ? chosen.add(name) : chosen.remove(name);
              onChanged();
            },
          ),
      ]);
}

Future<void> _sheet(
  BuildContext context, {
  required String title,
  required String save,
  required Future<bool> Function() onSave,
  required List<Widget> Function(BuildContext, StateSetter) builder,
}) {
  return showLavkooSheet<void>(
      context,
      (_) => StatefulBuilder(
            builder: (context, setState) => LavkooSheetWidget(
              title: title,
              actions: [
                _SubmitButton(
                    label: getTranslated(save, context)!, onPressed: onSave)
              ],
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: builder(context, setState)),
            ),
          ));
}

class _SubmitButton extends StatelessWidget {
  final String label;
  final Future<bool> Function() onPressed;
  const _SubmitButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final SecurityController security = context.watch<SecurityController>();

    return FilledButton(
      onPressed: security.isSaving
          ? null
          : () async {
              final bool ok = await onPressed();
              if (ok && context.mounted) Navigator.pop(context);
            },
      child:
          Text(security.isSaving ? getTranslated('saving', context)! : label),
    );
  }
}
