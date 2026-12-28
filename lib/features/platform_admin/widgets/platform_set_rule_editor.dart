import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_sieve.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

const String _between = 'between';

/// A rule in one line, as it is read: what it is about, how it is compared, and with what.
String platformSetRuleText(BuildContext context, PlatformSetRule rule,
    List<PlatformProductCategory> names) {
  final Object? value = rule.value;
  final String field = PlatformAdminTexts.setField(context, rule.field);
  if (value is bool) {
    return '$field: ${PlatformAdminTexts.yesOrNo(context, value)}';
  }

  final List<String> parts = <String>[
    for (final Object? part in value is List ? value : <Object?>[value])
      _nameOf(part, rule, names),
  ];
  final String values = rule.operator == _between
      ? parts.join(' – ')
      : listed(context, parts);

  return '$field: ${PlatformAdminTexts.setOperator(context, rule.operator)} $values';
}

String _nameOf(
    Object? part, PlatformSetRule rule, List<PlatformProductCategory> names) {
  final int? id = names.isEmpty ? null : PlatformJson.integer(part);
  final String? name = names
      .where((PlatformProductCategory each) => each.id == id)
      .firstOrNull
      ?.name;
  if (name != null) return name;

  return part is num && part == part.roundToDouble()
      ? '${part.toInt()}'
      : '${part ?? ''}';
}

/// A rule while it is being written. It is a rule once all of it is there.
class PlatformSetRuleDraft {
  PlatformSetRuleDraft();

  factory PlatformSetRuleDraft.of(PlatformSetRule rule) {
    final PlatformSetRuleDraft draft = PlatformSetRuleDraft()
      .._fieldKey = rule.field
      ..operator = rule.operator;
    final Object? value = rule.value;
    if (value is bool) {
      draft.isYes = value;
    } else if (value is List && rule.operator != _between) {
      draft.ids.addAll(<int>[
        for (final Object? id in value)
          if (PlatformJson.integer(id) case final int id) id
      ]);
    } else {
      final List<Object?> numbers = value is List ? value : <Object?>[value];
      draft.first.text = _text(numbers.firstOrNull);
      if (numbers.length > 1) draft.second.text = _text(numbers[1]);
    }
    return draft;
  }

  PlatformSetField? field;
  String? _fieldKey;
  String? operator;
  final TextEditingController first = TextEditingController();
  final TextEditingController second = TextEditingController();
  final Set<int> ids = <int>{};
  bool isYes = true;

  static String _text(Object? number) =>
      number is num && number == number.roundToDouble()
          ? '${number.toInt()}'
          : '${number ?? ''}';

  /// Finds what the rule is about among what the server lists, for a rule that was read and not chosen here.
  void settle(List<PlatformSetField> fields) => field ??= fields
      .where((PlatformSetField each) => each.key == _fieldKey)
      .firstOrNull;

  void choose(PlatformSetField chosen) {
    field = chosen;
    operator = chosen.operators.firstOrNull;
    first.clear();
    second.clear();
    ids.clear();
  }

  bool get _isBetween => operator == _between;

  bool get isComplete => switch (field?.type) {
        null => false,
        PlatformSetField.boolean => true,
        PlatformSetField.set => ids.isNotEmpty,
        _ => num.tryParse(first.text) != null &&
            (!_isBetween || num.tryParse(second.text) != null),
      };

  PlatformSetRule get asRule => PlatformSetRule(
        field: field!.key,
        operator: operator!,
        value: switch (field!.type) {
          PlatformSetField.boolean => isYes,
          PlatformSetField.set => ids.toList(),
          _ => _isBetween
              ? <num>[num.parse(first.text), num.parse(second.text)]
              : num.parse(first.text),
        },
      );

  void dispose() {
    first.dispose();
    second.dispose();
  }
}

/// Writes one rule of a set: what it is about, how it is compared, and with what.
class PlatformSetRuleEditor extends StatelessWidget {
  final PlatformSetRuleDraft rule;
  final List<PlatformSetField> fields;

  /// The categories or the brands a rule about them chooses from.
  final List<PlatformProductCategory> names;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  const PlatformSetRuleEditor(
      {super.key,
      required this.rule,
      required this.fields,
      required this.names,
      required this.onChanged,
      required this.onRemove});

  @override
  Widget build(BuildContext context) => PlatformSieveTray(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooSelectWidget<String>(
                label: getTranslated('platform_admin_rule_about', context)!,
                isRequired: true,
                options: <String, String>{
                  for (final PlatformSetField field in fields)
                    field.key: PlatformAdminTexts.setField(context, field.key),
                },
                chosen: rule.field?.key,
                onChosen: (String key) {
                  rule.choose(fields.firstWhere(
                      (PlatformSetField field) => field.key == key));
                  onChanged();
                },
              ),
              if (rule.field case final PlatformSetField field) ...<Widget>[
                const SizedBox(height: 12),
                ..._comparison(context, field),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                      foregroundColor: LavkooPalette.of(context).error),
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(
                      getTranslated('platform_admin_remove_rule', context)!),
                ),
              ),
            ]),
      );

  List<Widget> _comparison(BuildContext context, PlatformSetField field) =>
      <Widget>[
        if (field.operators.length > 1) ...<Widget>[
          LavkooSelectWidget<String>(
            label: getTranslated('platform_admin_rule_compare', context)!,
            options: <String, String>{
              for (final String operator in field.operators)
                operator: PlatformAdminTexts.setOperator(context, operator),
            },
            chosen: rule.operator,
            onChosen: (String operator) {
              rule.operator = operator;
              onChanged();
            },
          ),
          const SizedBox(height: 12),
        ],
        ...switch (field.type) {
          PlatformSetField.boolean => <Widget>[
              PlatformChipRow<bool>(
                selected: rule.isYes,
                options: <PlatformChipOption<bool>>[
                  for (final bool isYes in const <bool>[true, false])
                    PlatformChipOption<bool>(
                        value: isYes,
                        label: PlatformAdminTexts.yesOrNo(context, isYes)),
                ],
                onSelected: (bool isYes) {
                  rule.isYes = isYes;
                  onChanged();
                },
              ),
            ],
          PlatformSetField.set => _choices(context, field),
          _ => <Widget>[
              _number(
                  rule.first,
                  field.operators.length > 1
                      ? getTranslated('platform_admin_rule_value', context)!
                      : PlatformAdminTexts.setOperator(
                          context, rule.operator!)),
              if (rule._isBetween)
                _number(rule.second,
                    getTranslated('platform_admin_rule_value_to', context)!),
            ],
        },
      ];

  Widget _number(TextEditingController number, String name) =>
      PlatformTextField(
        name: name,
        controller: number,
        isRequired: true,
        keyboard: const TextInputType.numberWithOptions(decimal: true),
        direction: TextDirection.ltr,
        formatters: <TextInputFormatter>[
          FilteringTextInputFormatter.allow(RegExp('[0-9.]'))
        ],
        onChanged: (_) => onChanged(),
      );

  List<Widget> _choices(BuildContext context, PlatformSetField field) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return <Widget>[
      Wrap(spacing: 6, runSpacing: 6, children: <Widget>[
        for (final PlatformProductCategory name in names)
          if (rule.ids.contains(name.id))
            InputChip(
              label: Text(name.name,
                  style: LavkooType.words(
                      14, FontWeight.w600, palette.text)),
              backgroundColor: palette.surface,
              deleteButtonTooltipMessage:
                  getTranslated('platform_admin_remove_rule', context),
              onDeleted: () {
                rule.ids.remove(name.id);
                onChanged();
              },
            ),
      ]),
      const SizedBox(height: 8),
      LavkooSelectWidget<int>(
        label: PlatformAdminTexts.setField(context, field.key),
        placeholder: getTranslated('platform_admin_rule_choose', context),
        isRequired: true,
        options: <int, String>{
          for (final PlatformProductCategory name in names) name.id: name.name,
        },
        chosen: null,
        isTaken: rule.ids.contains,
        onChosen: (int id) {
          rule.ids.add(id);
          onChanged();
        },
      ),
    ];
  }
}
