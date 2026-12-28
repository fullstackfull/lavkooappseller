import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/domain/rights_in_words.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/key_of_a_system_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/rights_to_tick_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

Future<void> showKeySheet(BuildContext context, SecurityController security) =>
    showLavkooSheet<void>(context, (_) => _KeySheet(security: security));

/// Asks before a key stops opening the shop.
Future<void> askToRevokeKey(
        BuildContext context, SecurityController security, ApiKeyModel key) =>
    showLavkooSheet<void>(
      context,
      (BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('revoke_key', context)!,
        action: getTranslated('revoke', context)!,
        icon: Icons.block_rounded,
        isGrave: true,
        done: getTranslated('key_was_revoked', context)!,
        refused: getTranslated('nothing_was_changed', context)!,
        about: (BuildContext context, bool isDone) => _KeyOnStage(
            begins: 'sk_seller_${key.prefix}',
            isUsable: !isDone,
            name: key.name),
        onDeed: () => security.revokeKey(key.id),
        child: Text(
            getTranslated(
                'anything_using_this_key_stops_working_immediately', context)!,
            style: LavkooType.note.copyWith(
                height: 1.6, color: LavkooPalette.of(context).secondText)),
      ),
    );

/// Cuts a key for another system: what it is for, and what it opens.
class _KeySheet extends StatefulWidget {
  const _KeySheet({required this.security});

  final SecurityController security;

  @override
  State<_KeySheet> createState() => _KeySheetState();
}

class _KeySheetState extends State<_KeySheet> {
  final TextEditingController name = TextEditingController();
  final Set<String> _chosen = <String>{};
  bool _isSaid = false;

  bool get _hasName => name.text.trim().isNotEmpty;

  /// Only what whoever cuts the key may do themselves: a key would lack the rest without a word.
  Map<String, List<String>> get _kinds {
    final Set<String> grantable = widget.security.grantableScopes.toSet();
    final Map<String, List<String>> kinds = <String, List<String>>{
      for (final MapEntry<String, List<String>> kind
          in widget.security.permissionGroups.entries)
        kind.key: kind.value.where(grantable.remove).toList(),
    };

    return <String, List<String>>{
      ...kinds,
      if (grantable.isNotEmpty) 'other': grantable.toList(),
    };
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  bool _mayGo() {
    setState(() => _isSaid = true);
    return _hasName;
  }

  /// The key lies on the page behind the sheet once it is cut.
  Future<String?> _cut() async {
    final String? refusal = await widget.security
        .issueKey(name: name.text.trim(), scopes: _chosen.toList());
    if (refusal == null && mounted) Navigator.pop(context);

    return refusal;
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('issue_key', context)!,
        action: getTranslated('create', context)!,
        icon: Icons.key_rounded,
        done: getTranslated('key_was_cut', context)!,
        refused: getTranslated('key_was_not_cut', context)!,
        filled: '${name.text} ${_chosen.join(' ')}',
        mayGo: _mayGo,
        onDeed: _cut,
        about: (BuildContext context, _) => _KeyOnStage(
          begins: 'sk_seller_',
          isUsable: _chosen.isNotEmpty,
          name: _chosen.isEmpty
              ? getTranslated('can_read_nothing', context)!
              : rightsInWords(
                  context, _chosen, widget.security.permissionGroups),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooFieldWidget(
              name: getTranslated('what_is_this_key_for', context)!,
              isRequired: true,
              fault: _isSaid && !_hasName
                  ? getTranslated('write_the_name', context)
                  : null,
              child: TextField(
                controller: name,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                    hintText: getTranslated('key_name_example', context)),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                  start: 4, top: 8, bottom: 14),
              child: Text(getTranslated('give_it_only_what_it_needs', context)!,
                  style: LavkooType.label.copyWith(
                      height: 1.5, color: LavkooPalette.of(context).text)),
            ),
            RightsToTickWidget(
              kinds: _kinds,
              chosen: _chosen,
              onChanged: (String right, bool isGiven) => setState(
                  () => isGiven ? _chosen.add(right) : _chosen.remove(right)),
            ),
          ],
        ),
      );
}

class _KeyOnStage extends StatelessWidget {
  const _KeyOnStage(
      {required this.begins, required this.isUsable, required this.name});

  final String begins;
  final bool isUsable;
  final String name;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: <Widget>[
            KeyOfASystemWidget(begins: begins, isUsable: isUsable),
            Text(name,
                style: LavkooType.note.copyWith(
                    fontSize: 15, height: 1.5, color: LavkooPalette.dark.text)),
          ],
        ),
      );
}
