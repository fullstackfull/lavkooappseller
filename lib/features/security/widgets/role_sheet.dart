import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/domain/rights_in_words.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/key_ring_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/rights_to_tick_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

Future<void> showRoleSheet(BuildContext context, SecurityController security,
        {SellerRoleModel? role}) =>
    showLavkooSheet<void>(
        context, (_) => _RoleSheet(security: security, role: role));

/// Asks before a ring is taken from everybody who holds it.
Future<void> askToDeleteRole(BuildContext context, SecurityController security,
        SellerRoleModel role) =>
    showLavkooSheet<void>(
      context,
      (BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('delete_role', context)!,
        action: getTranslated('delete', context)!,
        icon: Icons.delete_outline_rounded,
        isGrave: true,
        done: getTranslated('role_was_deleted', context)!,
        refused: getTranslated('role_was_not_deleted', context)!,
        about: (BuildContext context, bool isDone) => _RingOnStage(
            name: role.name,
            keys: isDone ? 0 : role.permissions.length,
            may: '${getTranslated('people_holding_it', context)}: '
                '${role.staffCount}'),
        onDeed: () => security.deleteRole(role.id),
        child: Text(
            getTranslated(
                'anybody_holding_this_role_keeps_their_account_and_loses_its_rights',
                context)!,
            style: LavkooType.note.copyWith(
                height: 1.6, color: LavkooPalette.of(context).secondText)),
      ),
    );

/// A ring that is put together: a key goes on it for every right that is ticked.
class _RoleSheet extends StatefulWidget {
  const _RoleSheet({required this.security, this.role});

  final SecurityController security;
  final SellerRoleModel? role;

  @override
  State<_RoleSheet> createState() => _RoleSheetState();
}

class _RoleSheetState extends State<_RoleSheet> {
  late final TextEditingController name =
      TextEditingController(text: widget.role?.name ?? '');
  late final Set<String> _chosen = <String>{...?widget.role?.permissions};
  bool _isSaid = false;

  String get _name => name.text.trim();

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  bool _mayGo() {
    setState(() => _isSaid = true);
    return _name.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final bool isNew = widget.role == null;

    return LavkooDeedSheetWidget(
      title: getTranslated(isNew ? 'add_role' : 'edit_role', context)!,
      action: getTranslated('save', context)!,
      done: getTranslated('role_was_saved', context)!,
      refused: getTranslated('role_was_not_saved', context)!,
      filled: '$_name ${_chosen.join(' ')}',
      mayGo: _mayGo,
      onDeed: () => widget.security.saveRole(
          id: widget.role?.id, name: _name, permissions: _chosen.toList()),
      about: (BuildContext context, _) => _RingOnStage(
        name: _name.isEmpty ? getTranslated('role_name', context)! : _name,
        keys: _chosen.length,
        may: _chosen.isEmpty
            ? getTranslated('can_sign_in_and_do_nothing', context)!
            : rightsInWords(context, _chosen, widget.security.permissionGroups),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooFieldWidget(
            name: getTranslated('role_name', context)!,
            isRequired: true,
            fault: _isSaid && _name.isEmpty
                ? getTranslated('write_the_name', context)
                : null,
            child: TextField(
              controller: name,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                  hintText: getTranslated('role_name_example', context)),
            ),
          ),
          Padding(
            padding:
                const EdgeInsetsDirectional.only(start: 4, top: 8, bottom: 14),
            child: Text(getTranslated('what_the_role_may_do', context)!,
                style: LavkooType.title
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
          RightsToTickWidget(
            kinds: widget.security.permissionGroups,
            chosen: _chosen,
            onChanged: (String right, bool isGiven) => setState(
                () => isGiven ? _chosen.add(right) : _chosen.remove(right)),
          ),
        ],
      ),
    );
  }
}

class _RingOnStage extends StatelessWidget {
  const _RingOnStage(
      {required this.name, required this.keys, required this.may});

  final String name;
  final int keys;
  final String may;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.fromLTRB(10, 12, 18, 12),
        child: Row(spacing: 10, children: <Widget>[
          KeyRingWidget(keys: keys, size: 104),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: <Widget>[
                LavkooNameText(name,
                    maxLines: 2,
                    style: LavkooType.words(
                        19, FontWeight.w800, LavkooPalette.dark.text)),
                Text(may,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.note.copyWith(
                        height: 1.5, color: LavkooPalette.dark.secondText)),
              ],
            ),
          ),
        ]),
      );
}
