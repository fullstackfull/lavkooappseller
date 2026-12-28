import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/domain/rights_in_words.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/key_ring_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/role_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The rings of the shop: what the holder of each may open, and how many hold it.
class RolesOfTheShopWidget extends StatelessWidget {
  const RolesOfTheShopWidget({super.key, required this.security});

  final SecurityController security;

  @override
  Widget build(BuildContext context) {
    if (security.roles.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.lock,
        title: getTranslated('no_roles_yet', context)!,
        note: getTranslated('no_roles_yet_note', context),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (int index, SellerRoleModel role) in security.roles.indexed)
          _Role(
            role: role,
            may: role.permissions.isEmpty
                ? getTranslated('can_sign_in_and_do_nothing', context)!
                : rightsInWords(
                    context, role.permissions, security.permissionGroups),
            onEdit: () => showRoleSheet(context, security, role: role),
            onDelete: () => askToDeleteRole(context, security, role),
          ).animateListEntrance(index),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, top: 10),
          child: Text(
              getTranslated(
                  'a_change_here_takes_effect_on_the_next_request', context)!,
              style: LavkooType.note.copyWith(
                  height: 1.5, color: LavkooPalette.of(context).mutedText)),
        ),
      ],
    );
  }
}

class _Role extends StatelessWidget {
  const _Role({
    required this.role,
    required this.may,
    required this.onEdit,
    required this.onDelete,
  });

  final SellerRoleModel role;
  final String may;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsDirectional.fromSTEB(10, 14, 4, 16),
      onTap: onEdit,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: <Widget>[
          KeyRingWidget(keys: role.permissions.length),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 6),
                LavkooNameText(role.name,
                    maxLines: 2,
                    style: LavkooType.title.copyWith(color: palette.text)),
                const SizedBox(height: 4),
                Text(may,
                    style: LavkooType.note
                        .copyWith(height: 1.55, color: palette.secondText)),
                const SizedBox(height: 8),
                Text(
                    '${getTranslated('people_holding_it', context)}: '
                    '${role.staffCount}',
                    style: LavkooType.small.copyWith(color: palette.warning)),
              ],
            ),
          ),
          LavkooMoreWidget(actions: <LavkooAction>[
            LavkooAction(
                icon: Icons.edit_outlined,
                name: getTranslated('edit', context)!,
                onTap: onEdit),
            LavkooAction(
                icon: Icons.delete_outline_rounded,
                name: getTranslated('delete', context)!,
                onTap: onDelete,
                isDanger: true),
          ]),
        ],
      ),
    );
  }
}
