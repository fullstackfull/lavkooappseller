import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_product_sets_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_set_rule_editor.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_sieve.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_switch_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The sets of products a section of a theme can be filled from (F-048). A set is a list of rules and never a list of
/// products, and it belongs to every market, so only an operator of all of them changes one.
class PlatformAdminProductSetsScreen extends StatefulWidget {
  final PlatformAdminProductSetsController part;

  const PlatformAdminProductSetsScreen({super.key, required this.part});

  @override
  State<PlatformAdminProductSetsScreen> createState() =>
      _PlatformAdminProductSetsScreenState();
}

enum _View { list, set, form }

class _PlatformAdminProductSetsScreenState
    extends State<PlatformAdminProductSetsScreen> {
  _View _view = _View.list;
  int? _opened;

  PlatformAdminProductSetsController get _part => widget.part;

  void _go(_View view) {
    _part.forgetRefusal();
    setState(() => _view = view);
  }

  void _open(int setId) {
    _part.open(setId, force: true);
    _opened = setId;
    _go(_View.set);
  }

  void _backToTheList() {
    _opened = null;
    _go(_View.list);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          final int? opened = _opened;
          if (_part.needsOneMarket || _view == _View.list) {
            return _list(context);
          }
          if (_view == _View.form) {
            return _SetForm(
                part: _part,
                seen: opened == null ? null : _part.set.value,
                onBack: opened == null ? _backToTheList : () => _go(_View.set));
          }

          return _SetPage(
              part: _part,
              setId: opened!,
              onBack: _backToTheList,
              onEdit: () => _go(_View.form));
        },
      );

  Widget _list(BuildContext context) =>
      PlatformManagedListView<PlatformProductSet>(
        part: _part,
        held: _part.sets,
        onLoad: _part.load,
        onLoadMore: _part.loadMore,
        chooseOneMarket:
            getTranslated('platform_admin_product_sets_one_market', context)!,
        nothingHere: getTranslated('platform_admin_no_product_sets', context)!,
        gap: 14,
        emptyScene: LavkooScene.parcelOpen,
        foot: _part.may(PlatformCapability.productSetDrafts) &&
                _part.sets.value != null
            ? PlatformFormFoot(
                text: getTranslated('platform_admin_new_product_set', context)!,
                icon: Icons.add_rounded,
                isBusy: false,
                onPressed: () {
                  _opened = null;
                  _go(_View.form);
                },
              )
            : null,
        above: <Widget>[
          Text(getTranslated('platform_admin_product_sets_note', context)!,
              style: LavkooType.note.copyWith(
                  height: 1.55, color: LavkooPalette.of(context).secondText)),
          const SizedBox(height: 16),
        ],
        tileOf: (PlatformProductSet set) => PlatformAdminPanel(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(children: <Widget>[
                  Expanded(
                    child: LavkooNameText(set.name,
                        style: LavkooType.words(17, FontWeight.w800,
                            LavkooPalette.of(context).text)),
                  ),
                  const SizedBox(width: 10),
                  PlatformOnOffTag(row: set),
                ]),
                const SizedBox(height: 14),
                PlatformSieve(
                  rules: <String>[
                    for (final PlatformSetRule rule in set.rules)
                      platformSetRuleText(
                          context, rule, _part.namesFor(rule.field)),
                  ],
                  none: getTranslated('platform_admin_set_no_rules', context),
                ),
                const SizedBox(height: 8),
                Text(
                    '${getTranslated('platform_admin_sorted_by', context)}: ${PlatformAdminTexts.setSort(context, set.sortBy)}',
                    textAlign: TextAlign.center,
                    style: LavkooType.note
                        .copyWith(color: LavkooPalette.of(context).secondText)),
                const SizedBox(height: 12),
                TextButton.icon(
                  style: platformActionStyle(context),
                  onPressed: () => _open(set.id),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(getTranslated(
                      'platform_admin_open_product_set', context)!),
                ),
              ]),
        ),
      );
}

class _SetPage extends StatelessWidget {
  final PlatformAdminProductSetsController part;
  final int setId;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const _SetPage(
      {required this.part,
      required this.setId,
      required this.onBack,
      required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return PlatformInsidePage(
      title: part.set.value?.name ??
          getTranslated('platform_admin_product_sets', context)!,
      note: PlatformAdminTexts.marketName(context, part.session.market),
      onBack: onBack,
      onRefresh: () => part.open(setId, force: true),
      children: <Widget>[
        PlatformRefusalView(
            part: part, onReadAgain: () => part.readAgain(setId)),
        PlatformHeldView<PlatformProductSet>(
          held: part.set,
          onRetry: () => part.open(setId, force: true),
          builder: (BuildContext context, PlatformProductSet set) => <Widget>[
            _sieve(context, set),
            const SizedBox(height: 28),
            LavkooSectionTitleWidget(
                title: getTranslated('platform_admin_set_products', context)!,
                padding: const EdgeInsets.only(bottom: 10)),
            if (set.products.isEmpty)
              Text(getTranslated('platform_admin_set_empty', context)!,
                  style: LavkooType.note.copyWith(
                      height: 1.5,
                      color: LavkooPalette.of(context).secondText)),
            for (final (int at, String product) in set.products.indexed)
              _Fallen(at: at, name: product),
          ],
        ),
      ],
    );
  }

  Widget _sieve(BuildContext context, PlatformProductSet set) =>
      LavkooStageWidget(
        margin: EdgeInsets.zero,
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);
          final TextStyle quiet =
              LavkooType.note.copyWith(height: 1.5, color: palette.secondText);

          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(children: <Widget>[
                  Expanded(
                    child: Text(
                        getTranslated('platform_admin_set_rules', context)!,
                        style: LavkooType.words(
                            17, FontWeight.w800, palette.text)),
                  ),
                  PlatformOnOffTag(row: set),
                ]),
                const SizedBox(height: 16),
                PlatformSieve(
                  rules: <String>[
                    for (final PlatformSetRule rule in set.rules)
                      platformSetRuleText(
                          context, rule, part.namesFor(rule.field)),
                  ],
                  none: getTranslated('platform_admin_set_no_rules', context),
                ),
                const SizedBox(height: 8),
                Text(
                    '${getTranslated('platform_admin_sorted_by', context)}: ${PlatformAdminTexts.setSort(context, set.sortBy)}',
                    textAlign: TextAlign.center,
                    style: quiet),
                const SizedBox(height: 14),
                if (!set.mayChange)
                  Text(
                      PlatformAdminTexts.notPossible(
                          context, 'product_set_belongs_to_every_market'),
                      style: quiet)
                else
                  Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                    if (part.may(PlatformCapability.productSetSwitch))
                      PlatformSwitchButton(
                        part: part,
                        row: set,
                        questionOn: getTranslated(
                            'platform_admin_set_on_question', context)!,
                        questionOff: getTranslated(
                            'platform_admin_set_off_question', context)!,
                        onSwitch: () => part.switchIt(set),
                      ),
                    if (part.may(PlatformCapability.productSetChanges))
                      TextButton.icon(
                        style: platformActionStyle(context),
                        onPressed: part.isWriting ? null : onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(getTranslated('edit', context)!),
                      ),
                  ]),
              ]);
        }),
      );
}

/// A product that fell through every sieve, in the place it has in the set.
class _Fallen extends StatelessWidget {
  const _Fallen({required this.at, required this.name});

  final int at;
  final String name;

  static const double _bottle = 34;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: <Widget>[
          LavkooBottleWidget(
              bottle: LavkooBottle.values[at % LavkooBottle.values.length],
              level: .7,
              state: LavkooLevel.plenty,
              height: _bottle),
          const SizedBox(width: 14),
          Expanded(
            child: LavkooNameText(name,
                style: LavkooType.words(
                        14, FontWeight.w600, LavkooPalette.of(context).text)
                    .copyWith(height: 1.45)),
          ),
        ]),
      );
}

/// A new set, or the name, the rules and the order of the one that is open.
class _SetForm extends StatefulWidget {
  final PlatformAdminProductSetsController part;
  final PlatformProductSet? seen;
  final VoidCallback onBack;

  const _SetForm(
      {required this.part, required this.seen, required this.onBack});

  @override
  State<_SetForm> createState() => _SetFormState();
}

class _SetFormState extends State<_SetForm> {
  static const int _longestName = 120;

  late final PlatformProductSet? _seen = widget.seen;
  late final TextEditingController _name =
      TextEditingController(text: _seen?.name);
  late final List<PlatformSetRuleDraft> _rules = <PlatformSetRuleDraft>[
    for (final PlatformSetRule rule
        in _seen?.rules ?? const <PlatformSetRule>[])
      PlatformSetRuleDraft.of(rule),
  ];
  late String? _sortBy = _seen?.sortBy ?? _part.sorts.firstOrNull;

  PlatformAdminProductSetsController get _part => widget.part;

  @override
  void dispose() {
    _name.dispose();
    for (final PlatformSetRuleDraft rule in _rules) {
      rule.dispose();
    }
    super.dispose();
  }

  void _addRule() => setState(() => _rules.add(PlatformSetRuleDraft()));

  void _removeRule(PlatformSetRuleDraft rule) {
    setState(() => _rules.remove(rule));
    rule.dispose();
  }

  bool get _isComplete =>
      _name.text.trim().isNotEmpty &&
      _sortBy != null &&
      _rules.every((PlatformSetRuleDraft rule) => rule.isComplete);

  String _rulesText(Iterable<PlatformSetRule> rules) => rules
      .map((PlatformSetRule rule) =>
          platformSetRuleText(context, rule, _part.namesFor(rule.field)))
      .join('\n');

  List<PlatformChange> _changes() => PlatformChange.among(<PlatformChange>[
        PlatformChange(
            name: getTranslated('name', context)!,
            before: _seen?.name ?? '',
            after: _name.text.trim(),
            isFigure: false),
        PlatformChange(
            name: getTranslated('platform_admin_set_rules', context)!,
            before: _rulesText(_seen?.rules ?? const <PlatformSetRule>[]),
            after: _rulesText(_rules
                .where((PlatformSetRuleDraft rule) => rule.isComplete)
                .map((PlatformSetRuleDraft rule) => rule.asRule)),
            isFigure: false),
        if (_sortBy != null)
          PlatformChange(
              name: getTranslated('platform_admin_sorted_by', context)!,
              before: _seen == null
                  ? ''
                  : PlatformAdminTexts.setSort(context, _seen.sortBy),
              after: PlatformAdminTexts.setSort(context, _sortBy!),
              isFigure: false),
      ]);

  Future<void> _save() async {
    final PlatformSetForm form = PlatformSetForm(
      name: _name.text,
      rules: <PlatformSetRule>[
        for (final PlatformSetRuleDraft rule in _rules) rule.asRule
      ],
      sortBy: _sortBy!,
    );
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: _title(context),
      question: getTranslated(
          _seen == null
              ? 'platform_admin_new_product_set_question'
              : 'platform_admin_edit_product_set_question',
          context)!,
      changes: _seen == null ? const <PlatformChange>[] : _changes(),
      act: () => _part.save(form, seen: _seen),
      done: getTranslated(
          _seen == null ? 'platform_admin_draft_saved' : 'platform_admin_saved',
          context)!,
    );
    if (isDone) widget.onBack();
  }

  Future<void> _readAgain() async {
    await _part.readAgain(_seen!.id);
    widget.onBack();
  }

  String _title(BuildContext context) => getTranslated(
      _seen == null
          ? 'platform_admin_new_product_set'
          : 'platform_admin_edit_product_set',
      context)!;

  @override
  Widget build(BuildContext context) {
    for (final PlatformSetRuleDraft rule in _rules) {
      rule.settle(_part.fields);
    }
    final List<String> refused = _part.refusal?.fields ?? const <String>[];
    final bool isChanged = _seen == null
        ? _name.text.isNotEmpty || _rules.isNotEmpty
        : _changes().isNotEmpty;

    return PlatformInsidePage(
      title: _title(context),
      onBack: widget.onBack,
      hasUnsaved: isChanged,
      foot: PlatformFormFoot(
        text: getTranslated(
            _seen == null ? 'platform_admin_save_draft' : 'save', context)!,
        isBusy: _part.isWriting,
        onPressed: isChanged && _isComplete ? _save : null,
      ),
      children: <Widget>[
        PlatformRefusalView(part: _part, onReadAgain: _readAgain),
        Text(getTranslated('platform_admin_set_form_note', context)!,
            style: LavkooType.note.copyWith(
                height: 1.55, color: LavkooPalette.of(context).secondText)),
        const SizedBox(height: 18),
        PlatformTextField(
          name: getTranslated('name', context)!,
          controller: _name,
          isRequired: true,
          most: _longestName,
          error: PlatformAdminTexts.fieldError(context, refused, 'name'),
          onChanged: (_) => setState(() {}),
        ),
        for (final PlatformSetRuleDraft rule in _rules)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PlatformSetRuleEditor(
              key: ObjectKey(rule),
              rule: rule,
              fields: _part.fields,
              names: <PlatformProductCategory>[
                if (rule.field != null) ..._part.namesFor(rule.field!.key)
              ],
              onChanged: () => setState(() {}),
              onRemove: () => _removeRule(rule),
            ),
          ),
        if (refused.contains('rules')) ...<Widget>[
          Text(getTranslated('platform_admin_field_refused', context)!,
              style: LavkooType.small
                  .copyWith(color: LavkooPalette.of(context).error)),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: _addRule,
          icon: const Icon(Icons.add_rounded),
          label: Text(getTranslated('platform_admin_add_rule', context)!),
        ),
        const SizedBox(height: 16),
        LavkooSelectWidget<String>(
          label: getTranslated('platform_admin_sorted_by', context)!,
          isRequired: true,
          options: <String, String>{
            for (final String sort in _part.sorts)
              sort: PlatformAdminTexts.setSort(context, sort),
          },
          chosen: _sortBy,
          onChosen: (String sort) => setState(() => _sortBy = sort),
        ),
      ],
    );
  }
}
