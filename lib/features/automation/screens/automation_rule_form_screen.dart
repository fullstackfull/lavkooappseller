import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/controllers/automation_controller.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';

/// Writing or rewriting one rule.
///
/// The form is built from the server's catalogue rather than from a list in the
/// app: which actions a trigger accepts, and which settings each one needs, are
/// the server's answer. A hard-coded form would let a seller build a rule the
/// server then refuses, or hide a trigger the server has started offering.
class AutomationRuleFormScreen extends StatefulWidget {
  final AutomationRuleModel? rule;

  const AutomationRuleFormScreen({super.key, this.rule});

  @override
  State<AutomationRuleFormScreen> createState() => _AutomationRuleFormScreenState();
}

class _AutomationRuleFormScreenState extends State<AutomationRuleFormScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _cap = TextEditingController(text: '50');
  final TextEditingController _cooldown = TextEditingController(text: '15');
  final Map<String, TextEditingController> _settings = <String, TextEditingController>{};

  String? _trigger;
  String? _action;

  @override
  void initState() {
    super.initState();

    final AutomationRuleModel? rule = widget.rule;
    if (rule != null) {
      _name.text = rule.name;
      _trigger = rule.trigger;
      _action = rule.action;
      _cap.text = '${rule.maxActionsPerRun}';
      _cooldown.text = '${rule.cooldownMinutes}';
      rule.triggerSettings.forEach((key, value) => _controller('trigger_settings.$key').text = '$value');
      rule.actionSettings.forEach((key, value) => _controller('action_settings.$key').text = '$value');
      // The scope arrives as id lists and is edited as text, the same way the
      // web edits it until there is a picker on both.
      rule.scope.forEach((key, value) =>
          _controller('scope.$key').text = value is List ? value.join(',') : '$value');
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _cap.dispose();
    _cooldown.dispose();
    for (final TextEditingController controller in _settings.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controller(String key) =>
      _settings.putIfAbsent(key, () => TextEditingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated(widget.rule == null ? 'new_rule' : 'edit_rule', context),
      ),
      body: Consumer<AutomationController>(
        builder: (context, automation, _) {
          final AutomationCatalogueModel? catalogue = automation.catalogue;
          if (catalogue == null) {
            return const LavkooBonesWidget(height: 150, count: 4, padding: EdgeInsets.fromLTRB(16, 8, 16, 0));
          }

          final AutomationTriggerOption? trigger =
              _trigger == null ? null : catalogue.trigger(_trigger!);
          final AutomationActionOption? action = _action == null ? null : catalogue.action(_action!);

          return Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  _field(context, _name, 'rule_name', automation.fieldErrors['name']),
                  const SizedBox(height: 14),

                  LavkooGroupWidget(
                    title: getTranslated('when', context) ?? '',
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _dropdown(
                        context,
                        label: 'rule_watches',
                        value: _trigger,
                        options: catalogue.triggers.map((t) => t.key).toList(),
                        prefix: 'trigger_',
                        error: automation.fieldErrors['trigger'],
                        onChanged: (value) => setState(() {
                          _trigger = value;
                          // The action may no longer be legal for the new trigger. Kept
                          // when it still is, so changing a threshold's trigger does not
                          // silently discard the action the seller already chose.
                          final AutomationTriggerOption? next = catalogue.trigger(value ?? '');
                          if (next != null && _action != null && !next.actions.contains(_action)) {
                            _action = null;
                          }
                        }),
                      ),
                      if (trigger != null) ..._settingFields(context, automation, 'trigger_settings', trigger.fields),
                    ]),
                  ),

                  LavkooGroupWidget(
                    title: getTranslated('then', context) ?? '',
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _dropdown(
                        context,
                        label: 'rule_does',
                        value: _action,
                        // Only the actions this trigger accepts: the server refuses the rest.
                        options: trigger?.actions ?? const <String>[],
                        prefix: 'action_',
                        error: automation.fieldErrors['action'],
                        onChanged: (value) => setState(() => _action = value),
                      ),
                      if (action != null) ...[
                        _classification(context, action.classification),
                        ..._settingFields(context, automation, 'action_settings', action.fields),
                      ],
                    ]),
                  ),

                  LavkooGroupWidget(
                    title: getTranslated('limits', context) ?? '',
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _note('limits_explained'),
                      _field(context, _cap, 'most_changes_in_one_run',
                          automation.fieldErrors['max_actions_per_run'], numeric: true),
                      const SizedBox(height: 14),
                      _field(context, _cooldown, 'wait_between_runs_minutes',
                          automation.fieldErrors['cooldown_minutes'], numeric: true),
                    ]),
                  ),

                  LavkooGroupWidget(
                    title: getTranslated('scope', context) ?? '',
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _note('scope_explained'),
                      ..._settingFields(context, automation, 'scope', catalogue.scope),
                    ]),
                  ),

                  if (widget.rule != null)
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: LavkooPalette.of(context).error),
                      onPressed: automation.isBusy ? null : () => _confirmDelete(context, automation),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      label: Text(getTranslated('delete_rule', context) ?? ''),
                    ),
                ],
              ),
            ),
            LavkooBottomBarWidget(children: [
              LavkooBusyButtonWidget(
                text: getTranslated('save', context) ?? '',
                isBusy: automation.isBusy,
                // The server refuses an action its safety table does not allow.
                onPressed: !(action?.classification.isSafe ?? true) ? null : () => _save(context, automation),
              ),
            ]),
          ]);
        },
      ),
    );
  }

  Widget _note(String words) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(getTranslated(words, context) ?? '',
        style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: LavkooPalette.of(context).mutedText)),
  );

  List<Widget> _settingFields(
    BuildContext context,
    AutomationController automation,
    String bag,
    List<AutomationSettingField> fields,
  ) =>
      fields
          .map((field) => Padding(
                padding: const EdgeInsets.only(top: 14),
                child: field.isChoice
                    ? _dropdown(
                        context,
                        label: 'setting_${field.key}',
                        value: _controller('$bag.${field.key}').text.isEmpty
                            ? null
                            : _controller('$bag.${field.key}').text,
                        options: field.options,
                        prefix: 'option_',
                        error: automation.fieldErrors['$bag.${field.key}'],
                        onChanged: (value) =>
                            setState(() => _controller('$bag.${field.key}').text = value ?? ''),
                      )
                    : _field(
                        context,
                        _controller('$bag.${field.key}'),
                        'setting_${field.key}',
                        automation.fieldErrors['$bag.${field.key}'],
                        numeric: field.isNumeric,
                        decimals: field.allowsDecimals,
                        help: _bounds(context, field),
                      ),
              ))
          .toList();

  /// What the server will accept, said before it is typed rather than after.
  String? _bounds(BuildContext context, AutomationSettingField field) {
    if (field.isIdList) return getTranslated('comma_separated_ids', context);
    if (field.min == null && field.max == null) return null;

    final String from = _plain(field.min);
    final String to = _plain(field.max);

    if (field.min != null && field.max != null) {
      return '${getTranslated('between', context) ?? ''} $from – $to';
    }

    return field.min != null
        ? '${getTranslated('at_least', context) ?? ''} $from'
        : '${getTranslated('at_most', context) ?? ''} $to';
  }

  String _plain(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble() ? '${value.toInt()}' : '$value';
  }

  /// The safety class is the server's answer, shown where the choice is made
  /// rather than discovered when saving is refused.
  Widget _classification(BuildContext context, AutomationClassification classification) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNoticeWidget(
      icon: classification.isSafe ? Icons.check_circle_outline_rounded : Icons.block_rounded,
      color: classification.isSafe ? palette.success : palette.warning,
      margin: const EdgeInsets.only(top: 12),
      child: Text([
        getTranslated('automation_class_${classification.type}', context) ?? '',
        if (classification.reason != null) getTranslated(classification.reason!, context) ?? '',
      ].join('\n')),
    );
  }

  Widget _field(
    BuildContext context,
    TextEditingController controller,
    String label,
    String? error, {
    bool numeric = false,
    bool decimals = true,
    String? help,
  }) =>
      TextField(
        controller: controller,
        keyboardType:
            numeric ? TextInputType.numberWithOptions(decimal: decimals) : TextInputType.text,
        inputFormatters: numeric
            // A whole-number setting refuses a decimal point at the keyboard,
            // because the server refuses it at the validator.
            ? [FilteringTextInputFormatter.allow(decimals ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'))]
            : const <TextInputFormatter>[],
        decoration: InputDecoration(
          labelText: getTranslated(label, context) ?? label,
          helperText: help,
          errorText: error,
        ),
      );

  Widget _dropdown(
    BuildContext context, {
    required String label,
    required String? value,
    required List<String> options,
    required String prefix,
    required ValueChanged<String?> onChanged,
    String? error,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LavkooSelectWidget<String>(
          label: getTranslated(label, context) ?? label,
          options: {for (final String option in options) option: getTranslated('$prefix$option', context) ?? option},
          chosen: options.contains(value) ? value : null,
          onChosen: options.isEmpty ? null : onChanged,
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, top: 6),
            child: Text(error, style: robotoRegular.copyWith(fontSize: 12.5, color: LavkooPalette.of(context).error)),
          ),
      ]);

  Future<void> _save(BuildContext context, AutomationController automation) async {
    final Map<String, Map<String, dynamic>> bags = <String, Map<String, dynamic>>{
      'trigger_settings': <String, dynamic>{},
      'action_settings': <String, dynamic>{},
      'scope': <String, dynamic>{},
    };

    _settings.forEach((key, controller) {
      final String text = controller.text.trim();
      if (text.isEmpty) return;

      final int split = key.indexOf('.');
      final String bag = key.substring(0, split);
      final String field = key.substring(split + 1);
      if (!bags.containsKey(bag)) return;

      // The scope's three fields are id lists whatever they are typed as. Sent
      // as lists so the server cleans and bounds them rather than parsing prose.
      bags[bag]![field] = bag == 'scope' ? _ids(text) : text;
    });

    final bool ok = await automation.saveRule({
      'name': _name.text.trim(),
      'trigger': _trigger,
      'action': _action,
      'trigger_settings': bags['trigger_settings'],
      'action_settings': bags['action_settings'],
      'scope': bags['scope'],
      'max_actions_per_run': int.tryParse(_cap.text.trim()) ?? 50,
      'cooldown_minutes': int.tryParse(_cooldown.text.trim()) ?? 15,
    }, id: widget.rule?.id);

    if (ok && context.mounted) Navigator.of(context).pop();
  }

  List<int> _ids(String text) => text
      .split(RegExp(r'[,\s]+'))
      .map((part) => int.tryParse(part.trim()) ?? 0)
      .where((id) => id > 0)
      .toList();

  Future<void> _confirmDelete(BuildContext context, AutomationController automation) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(getTranslated('delete_rule', context) ?? ''),
        // Says what deleting does and does not do: the record of what the rule
        // already did to the shop stays, because deleting the rule does not
        // un-happen it.
        content: Text(getTranslated('delete_rule_keeps_its_history', context) ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(getTranslated('cancel', context) ?? ''),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(getTranslated('delete', context) ?? '',
                style: robotoMedium.copyWith(color: LavkooPalette.of(context).error)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final bool ok = await automation.deleteRule(widget.rule!.id);
    if (ok && context.mounted) Navigator.of(context).pop();
  }
}
