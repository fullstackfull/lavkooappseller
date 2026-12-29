import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/domain/rights_in_words.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/person_in_the_shop_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/person_sheet.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Everybody who can act as the shop: who of them is in it at this moment, and what each may do.
class PeopleOfTheShopWidget extends StatelessWidget {
  const PeopleOfTheShopWidget({super.key, required this.security});

  final SecurityController security;

  @override
  Widget build(BuildContext context) {
    final Set<int> managed = <int>{
      for (final SellerStaffModel member in security.staff) member.id
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (security.access.isNotEmpty) _InTheShopNow(security.access),
        LavkooSectionTitleWidget(
          title: getTranslated('who_can_act_as_this_shop', context)!,
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
        ),
        for (final AccessHolderModel holder in security.access)
          if (holder.isOwner || !managed.contains(holder.id))
            _Person(
              name: holder.name ?? '',
              role: holder.isOwner
                  ? getTranslated('owner', context)!
                  : holder.role ?? getTranslated('no_role', context)!,
              may: holder.isOwner
                  ? getTranslated('may_do_everything', context)!
                  : null,
              isIn: holder.signedIn,
              lastSeen: holder.lastLoginAt,
            ),
        if (security.staff.isEmpty)
          LavkooEmptyWidget(
            scene: LavkooScene.door,
            title: getTranslated('nobody_else_yet', context)!,
            note: getTranslated('nobody_else_yet_note', context),
          ),
        for (final (int index, SellerStaffModel member)
            in security.staff.indexed)
          _Person(
            name: member.name,
            role: member.role ?? getTranslated('no_role', context)!,
            may: _mayDo(context, member),
            address: member.email,
            isIn: member.signedIn,
            isOff: !member.isActive,
            lastSeen: member.lastLoginAt,
            onTap: () => showStaffSheet(context, security, member: member),
            actions: <LavkooAction>[
              LavkooAction(
                  icon: Icons.edit_outlined,
                  name: getTranslated('edit', context)!,
                  onTap: () =>
                      showStaffSheet(context, security, member: member)),
              if (member.signedIn)
                LavkooAction(
                    icon: Icons.logout_rounded,
                    name: getTranslated('sign_out_everywhere', context)!,
                    onTap: () => signPersonOut(context, security, member)),
              LavkooAction(
                  icon: Icons.person_remove_outlined,
                  name: getTranslated('remove_person', context)!,
                  onTap: () => removePerson(context, security, member),
                  isDanger: true),
            ],
          ).animateListEntrance(index),
      ],
    );
  }

  String _mayDo(BuildContext context, SellerStaffModel member) {
    final List<String> rights = <String>[
      for (final SellerRoleModel role in security.roles)
        if (role.id == member.roleId) ...role.permissions,
    ];

    return rights.isEmpty
        ? getTranslated('can_sign_in_and_do_nothing', context)!
        : rightsInWords(context, rights, security.permissionGroups);
  }
}

/// How many of them have their session open, and who.
class _InTheShopNow extends StatelessWidget {
  const _InTheShopNow(this.holders);

  final List<AccessHolderModel> holders;

  static const double _gap = 10;
  static const double _narrowest = 52;
  static const double _widest = 72;

  @override
  Widget build(BuildContext context) {
    final int present =
        holders.where((AccessHolderModel holder) => holder.signedIn).length;

    return LavkooStageWidget(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooStageNameWidget(getTranslated('in_the_shop_now', context)!,
              note: getTranslated(
                  'signed_in_means_a_live_session_right_now', context),
              buttons: 0),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 10,
            children: <Widget>[
              LavkooCountWidget(present.grouped, size: 54),
              Text(
                  getTranslated('out_of_count', context)!
                      .replaceFirst('{count}', '${holders.length}'),
                  style: LavkooType.note.copyWith(
                      fontSize: 15, color: LavkooPalette.dark.secondText)),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(builder: _side),
        ],
      ),
    );
  }

  /// Side by side as wide as the stage lets them, and pushed with the finger once they are too many.
  Widget _side(BuildContext context, BoxConstraints room) {
    final int many = holders.length;
    final double each =
        ((room.maxWidth - _gap * (many - 1)) / many).clamp(_narrowest, _widest);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: <Widget>[
          for (final AccessHolderModel holder in holders)
            PersonInTheShopWidget(
                name: holder.name ?? '', isIn: holder.signedIn, width: each),
        ],
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({
    required this.name,
    required this.role,
    required this.isIn,
    this.may,
    this.address,
    this.lastSeen,
    this.isOff = false,
    this.onTap,
    this.actions = const <LavkooAction>[],
  });

  final String name;
  final String role;

  /// What the role lets them do, in words.
  final String? may;
  final String? address;
  final String? lastSeen;
  final bool isIn;
  final bool isOff;
  final VoidCallback? onTap;
  final List<LavkooAction> actions;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        LavkooType.note.copyWith(height: 1.5, color: palette.mutedText);

    return LavkooPaneWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding:
          EdgeInsetsDirectional.fromSTEB(14, 14, actions.isEmpty ? 16 : 4, 14),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: <Widget>[
          Opacity(
              opacity: isOff ? .5 : 1,
              child: LavkooFaceWidget(name: name, size: 44)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LavkooNameText(name,
                    maxLines: 2,
                    style: LavkooType.title.copyWith(color: palette.text)),
                Text(role,
                    style: LavkooType.label
                        .copyWith(fontSize: 13, color: palette.warning)),
                if (may != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(may!,
                        style: LavkooType.note
                            .copyWith(height: 1.5, color: palette.secondText)),
                  ),
                if (address?.isNotEmpty ?? false)
                  Text(address!,
                      textDirection: TextDirection.ltr, style: quiet),
                if (isOff)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LavkooPillWidget(
                        text: getTranslated('switched_off', context)!,
                        color: palette.mutedText),
                  )
                else if (!isIn && (lastSeen?.isNotEmpty ?? false))
                  Text(
                      '${getTranslated('last_seen', context)}: '
                      '${DayNames.moment(context, lastSeen)}',
                      style: quiet),
              ],
            ),
          ),
          if (actions.isNotEmpty) LavkooMoreWidget(actions: actions),
        ],
      ),
    );
  }
}
