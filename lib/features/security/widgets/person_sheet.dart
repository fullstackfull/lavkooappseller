import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/domain/rights_in_words.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/person_in_the_shop_widget.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

Future<void> showStaffSheet(BuildContext context, SecurityController security,
        {SellerStaffModel? member}) =>
    showLavkooSheet<void>(
        context, (_) => _PersonSheet(security: security, member: member));

Future<void> removePerson(BuildContext context, SecurityController security,
        SellerStaffModel member) =>
    _askAbout(
      context,
      member,
      title: 'remove_person',
      means: 'remove_this_person_from_the_shop',
      icon: Icons.person_remove_outlined,
      done: 'person_was_removed',
      isRemoval: true,
      onDeed: () => security.deleteStaff(member.id),
    );

Future<void> signPersonOut(BuildContext context, SecurityController security,
        SellerStaffModel member) =>
    _askAbout(
      context,
      member,
      title: 'sign_out_everywhere',
      means: 'signing_out_means',
      icon: Icons.logout_rounded,
      done: 'person_was_signed_out',
      onDeed: () => security.signOutStaff(member.id),
    );

Future<void> _askAbout(
  BuildContext context,
  SellerStaffModel member, {
  required String title,
  required String means,
  required IconData icon,
  required String done,
  required Future<String?> Function() onDeed,
  bool isRemoval = false,
}) =>
    showLavkooSheet<void>(
      context,
      (BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated(title, context)!,
        action: getTranslated(title, context)!,
        icon: icon,
        isGrave: isRemoval,
        done: getTranslated(done, context)!,
        refused: getTranslated('nothing_was_changed', context)!,
        about: (BuildContext context, bool isDone) => _PersonOnStage(
            name: member.name,
            isIn: member.signedIn && !isDone,
            isGone: isDone && isRemoval,
            says: member.role ?? getTranslated('no_role', context)!),
        onDeed: onDeed,
        child: Text(getTranslated(means, context)!,
            style: LavkooType.note.copyWith(
                height: 1.6, color: LavkooPalette.of(context).secondText)),
      ),
    );

/// Whoever comes to work in the shop, or a change to somebody who does.
class _PersonSheet extends StatefulWidget {
  const _PersonSheet({required this.security, this.member});

  final SecurityController security;
  final SellerStaffModel? member;

  @override
  State<_PersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends State<_PersonSheet> {
  static const int _withoutARole = 0;

  late final TextEditingController name =
      TextEditingController(text: widget.member?.name ?? '');
  late final TextEditingController email =
      TextEditingController(text: widget.member?.email ?? '');
  final TextEditingController password = TextEditingController();
  late int _roleId = widget.member?.roleId ?? _withoutARole;
  late bool _isActive = widget.member?.isActive ?? true;
  bool _isShown = false;
  bool _isSaid = false;

  bool get _isNew => widget.member == null;

  bool get _hasName => name.text.trim().isNotEmpty;
  bool get _hasAddress =>
      !_isNew || !EmailChecker.isNotValid(email.text.trim());
  bool get _hasPassword => !_isNew || password.text.isNotEmpty;

  SellerRoleModel? get _role => widget.security.roles
      .where((SellerRoleModel role) => role.id == _roleId)
      .firstOrNull;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  bool _mayGo() {
    setState(() => _isSaid = true);
    return _hasName && _hasAddress && _hasPassword;
  }

  String? _fault(bool isGiven, String words) =>
      _isSaid && !isGiven ? getTranslated(words, context) : null;

  String _mayDo(BuildContext context) {
    final List<String> rights = _role?.permissions ?? const <String>[];

    return rights.isEmpty
        ? getTranslated('can_sign_in_and_do_nothing', context)!
        : rightsInWords(context, rights, widget.security.permissionGroups);
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated(_isNew ? 'add_person' : 'edit_person', context)!,
        action: getTranslated('save', context)!,
        strip: _isNew ? LavkooStrip.doorOpen : LavkooStrip.ringsLink,
        done: getTranslated(
            _isNew ? 'person_may_come_in' : 'person_was_saved', context)!,
        refused: getTranslated('person_was_not_saved', context)!,
        filled:
            '${name.text}|${email.text}|${password.text}|$_roleId|$_isActive',
        mayGo: _mayGo,
        onDeed: () => widget.security.saveStaff(
          id: widget.member?.id,
          name: name.text.trim(),
          email: email.text.trim(),
          password: password.text,
          roleId: _roleId == _withoutARole ? null : _roleId,
          status: _isActive ? 'active' : 'inactive',
        ),
        about: (BuildContext context, bool isDone) => _PersonOnStage(
          name: name.text,
          isIn: _isActive && (isDone || (widget.member?.signedIn ?? false)),
          says: _mayDo(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _fields(context),
        ),
      );

  List<Widget> _fields(BuildContext context) => <Widget>[
        LavkooFieldWidget(
          name: getTranslated('name', context)!,
          isRequired: true,
          fault: _fault(_hasName, 'write_the_name'),
          child: TextField(
            controller: name,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_isNew)
          LavkooFieldWidget(
            name: getTranslated('email', context)!,
            isRequired: true,
            note: getTranslated('person_signs_in_with_it', context),
            fault: _fault(_hasAddress, 'write_a_whole_email'),
            child: TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                  hintText: 'name@example.com',
                  hintTextDirection: TextDirection.ltr),
            ),
          ),
        LavkooFieldWidget(
          name: getTranslated(
              _isNew ? 'password' : 'new_password_optional', context)!,
          isRequired: _isNew,
          note: _isNew
              ? null
              : getTranslated('a_new_password_ends_the_session', context),
          fault: _fault(_hasPassword, 'write_the_password'),
          child: TextField(
            controller: password,
            obscureText: !_isShown,
            textDirection: TextDirection.ltr,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              suffixIcon: IconButton(
                tooltip: getTranslated(
                    _isShown ? 'hide_password' : 'show_password', context),
                onPressed: () => setState(() => _isShown = !_isShown),
                icon: Icon(_isShown
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
              ),
            ),
          ),
        ),
        LavkooSelectWidget<int>(
          label: getTranslated('role', context)!,
          isNamedAbove: true,
          options: <int, String>{
            _withoutARole: getTranslated('no_role', context)!,
            for (final SellerRoleModel role in widget.security.roles)
              role.id: role.name,
          },
          chosen: _roleId,
          onChosen: (int role) => setState(() => _roleId = role),
        ),
        if (!_isNew)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: LavkooSwitchFieldWidget(
              title: getTranslated('may_sign_in', context)!,
              note: getTranslated(
                  'switching_this_off_ends_their_session_now', context),
              value: _isActive,
              onChanged: (bool isOn) => setState(() => _isActive = isOn),
            ),
          ),
      ];
}

/// Who it is about, in their niche, and what they may do.
class _PersonOnStage extends StatelessWidget {
  const _PersonOnStage({
    required this.name,
    required this.isIn,
    required this.says,
    this.isGone = false,
  });

  final String name;
  final bool isIn;
  final bool isGone;
  final String says;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        child: Row(spacing: 18, children: <Widget>[
          PersonInTheShopWidget(
              name: name, isIn: isIn, isGone: isGone, width: 72),
          Expanded(
            child: Text(says,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.note.copyWith(
                    fontSize: 15,
                    height: 1.55,
                    color: LavkooPalette.dark.text)),
          ),
        ]),
      );
}
