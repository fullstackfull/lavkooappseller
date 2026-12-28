import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_off_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/controllers/automation_controller.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_choice_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_machine_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_words.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Writing or rewriting one rule. The figure above the form is the rule as it stands so far: each choice
/// takes its place in it.
///
/// The form is built from the server's catalogue rather than from a list in the app: which actions a
/// trigger accepts, and which settings each one needs, are the server's answer.
class AutomationRuleFormScreen extends StatefulWidget {
  const AutomationRuleFormScreen({super.key, this.rule});

  final AutomationRuleModel? rule;

  @override
  State<AutomationRuleFormScreen> createState() =>
      _AutomationRuleFormScreenState();
}

class _AutomationRuleFormScreenState extends State<AutomationRuleFormScreen> {
  static const String _ofTrigger = 'trigger_settings';
  static const String _ofAction = 'action_settings';
  static const String _ofScope = 'scope';

  final TextEditingController _name = TextEditingController();
  final TextEditingController _cap = TextEditingController(text: '50');
  final TextEditingController _cooldown = TextEditingController(text: '15');
  final Map<String, TextEditingController> _settings =
      <String, TextEditingController>{};

  String? _trigger;
  String? _action;

  @override
  void initState() {
    super.initState();
    final AutomationRuleModel? rule = widget.rule;
    if (rule == null) return;

    _name.text = rule.name;
    _trigger = rule.trigger;
    _action = rule.action;
    _cap.text = '${rule.maxActionsPerRun}';
    _cooldown.text = '${rule.cooldownMinutes}';
    _fillIn(_ofTrigger, rule.triggerSettings);
    _fillIn(_ofAction, rule.actionSettings);
    _fillIn(_ofScope, rule.scope);
  }

  void _fillIn(String bag, Map<String, dynamic> values) {
    values.forEach((String key, dynamic value) => _controller('$bag.$key')
        .text = value is List ? value.join(', ') : '$value');
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _name,
      _cap,
      _cooldown,
      ..._settings.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controller(String key) =>
      _settings.putIfAbsent(key, TextEditingController.new);

  /// What is typed into the fields of one part of the form.
  Map<String, String> _typedInto(String bag) => <String, String>{
        for (final MapEntry<String, TextEditingController> field
            in _settings.entries)
          if (field.key.startsWith('$bag.') &&
              field.value.text.trim().isNotEmpty)
            field.key.substring(bag.length + 1): field.value.text.trim(),
      };

  void _watch(AutomationCatalogueModel catalogue, String trigger) {
    setState(() {
      _trigger = trigger;
      // An action the new trigger accepts as well stays chosen.
      if (!(catalogue.trigger(trigger)?.actions.contains(_action) ?? false)) {
        _action = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated(
              widget.rule == null ? 'new_rule' : 'edit_rule', context)),
      body: Consumer<AutomationController>(
        builder: (BuildContext context, AutomationController automation, _) {
          final AutomationCatalogueModel? catalogue = automation.catalogue;

          return catalogue == null
              ? LavkooUnreadWidget(
                  why: automation.whyNotRead('catalogue'),
                  again: automation.load,
                  waiting: const LavkooBonesWidget(
                      height: 150,
                      count: 4,
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 0)))
              : _form(context, automation, catalogue);
        },
      ),
    );
  }

  Widget _form(BuildContext context, AutomationController automation,
      AutomationCatalogueModel catalogue) {
    final AutomationTriggerOption? trigger = catalogue.trigger(_trigger ?? '');
    final AutomationActionOption? action = catalogue.action(_action ?? '');
    final bool mayRun = action?.classification.isSafe ?? true;

    return Column(children: <Widget>[
      Expanded(
        child: ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 20),
            children: <Widget>[
              LavkooStageWidget(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                child: ListenableBuilder(
                  listenable: Listenable.merge(_settings.values),
                  builder: (BuildContext context, _) => RuleMachineWidget(
                    trigger: _trigger,
                    action: _action,
                    state: trigger != null && action != null && mayRun
                        ? RuleState.working
                        : RuleState.resting,
                    triggerNotes: trigger == null
                        ? const <String>[]
                        : RuleWords.ofTrigger(context, _typedInto(_ofTrigger),
                            isNarrowed: _typedInto(_ofScope).isNotEmpty),
                    actionNotes: action == null
                        ? const <String>[]
                        : RuleWords.ofAction(context, _typedInto(_ofAction)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      LavkooFieldWidget(
                        name: getTranslated('rule_name', context)!,
                        isRequired: true,
                        child: TextField(
                          controller: _name,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                              errorText: automation.fieldErrors['name'],
                              errorMaxLines: 3),
                        ),
                      ),
                      _title(context, 'when'),
                      RuleChoiceWidget(
                        question: 'rule_watches',
                        options: <String>[
                          for (final AutomationTriggerOption option
                              in catalogue.triggers)
                            option.key,
                        ],
                        prefix: 'trigger_',
                        chosen: _trigger,
                        fault: automation.fieldErrors['trigger'],
                        onChosen: (String key) => _watch(catalogue, key),
                      ),
                      if (trigger != null)
                        ..._fields(
                            context, automation, _ofTrigger, trigger.fields),
                      _title(context, 'then'),
                      if (trigger == null)
                        Text(getTranslated('choose_what_the_rule_watches', context)!,
                            style: _quiet(context))
                      else
                        RuleChoiceWidget(
                          question: 'rule_does',
                          // Only what this trigger accepts: the server refuses the rest.
                          options: trigger.actions,
                          prefix: 'action_',
                          chosen: _action,
                          fault: automation.fieldErrors['action'],
                          onChosen: (String key) =>
                              setState(() => _action = key),
                        ),
                      if (action != null) ...<Widget>[
                        _Safety(classification: action.classification),
                        ..._fields(
                            context, automation, _ofAction, action.fields),
                      ],
                      _title(context, 'limits'),
                      Text(getTranslated('limits_explained', context)!,
                          style: _quiet(context)),
                      const SizedBox(height: 16),
                      _figure(_cap, 'most_changes_in_one_run',
                          automation.fieldErrors['max_actions_per_run']),
                      _figure(_cooldown, 'wait_between_runs_minutes',
                          automation.fieldErrors['cooldown_minutes']),
                      _title(context, 'scope'),
                      Text(getTranslated('scope_explained', context)!,
                          style: _quiet(context)),
                      ..._fields(
                          context, automation, _ofScope, catalogue.scope),
                      if (widget.rule != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                                foregroundColor:
                                    LavkooPalette.of(context).error),
                            onPressed: automation.isBusy
                                ? null
                                : () => _askToDelete(automation),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(getTranslated('delete_rule', context)!),
                          ),
                        ),
                    ]),
              ),
            ]),
      ),
      LavkooBottomBarWidget(children: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated('save', context)!,
          isBusy: automation.isBusy,
          onPressed: mayRun ? () => _save(automation) : null,
        ),
      ]),
    ]);
  }

  TextStyle _quiet(BuildContext context) => LavkooType.note
      .copyWith(height: 1.6, color: LavkooPalette.of(context).mutedText);

  Widget _title(BuildContext context, String words) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 4),
        child: Text(getTranslated(words, context)!,
            style: LavkooType.words(
                20, FontWeight.w800, LavkooPalette.of(context).text)),
      );

  Widget _figure(TextEditingController controller, String words, String? fault,
          {String? note, bool isRequired = false, bool isWhole = true}) =>
      LavkooFieldWidget(
        name: getTranslated(words, context)!,
        note: note,
        isRequired: isRequired,
        child: TextField(
          controller: controller,
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.numberWithOptions(decimal: !isWhole),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(
                isWhole ? RegExp('[0-9]') : RegExp('[0-9.]')),
          ],
          decoration: InputDecoration(errorText: fault, errorMaxLines: 3),
        ),
      );

  /// The settings of one part, as the server's catalogue names them. A kind of discount and its figure
  /// are one question and share a field.
  List<Widget> _fields(BuildContext context, AutomationController automation,
      String bag, List<AutomationSettingField> fields) {
    final bool isDiscount = <String>['discount_type', 'discount_value'].every(
        (String key) =>
            fields.any((AutomationSettingField field) => field.key == key));

    return <Widget>[
      const SizedBox(height: 18),
      if (isDiscount) _discount(context, automation, bag),
      for (final AutomationSettingField field in fields)
        if (!isDiscount ||
            field.key != 'discount_type' && field.key != 'discount_value')
          _field(context, automation, bag, field),
    ];
  }

  Widget _discount(
      BuildContext context, AutomationController automation, String bag) {
    final TextEditingController kind = _controller('$bag.discount_type');
    if (kind.text.isEmpty) kind.text = 'percent';

    return LavkooFieldWidget(
      name: getTranslated('setting_discount_value', context)!,
      isRequired: true,
      child: LavkooOffFieldWidget(
        controller: _controller('$bag.discount_value'),
        currencyMark: getTranslated('option_flat', context)!,
        isPercent: kind.text == 'percent',
        onPercent: (bool isPercent) =>
            setState(() => kind.text = isPercent ? 'percent' : 'flat'),
        fault: automation.fieldErrors['$bag.discount_value'] ??
            automation.fieldErrors['$bag.discount_type'],
      ),
    );
  }

  Widget _field(BuildContext context, AutomationController automation,
      String bag, AutomationSettingField field) {
    final TextEditingController controller = _controller('$bag.${field.key}');
    final String? fault = automation.fieldErrors['$bag.${field.key}'];
    final String words = 'setting_${field.key}';
    if (field.isNumeric) {
      return _figure(controller, words, fault,
          note: _bounds(context, field),
          isRequired: field.required,
          isWhole: !field.allowsDecimals);
    }

    return LavkooFieldWidget(
      name: getTranslated(words, context) ?? field.key,
      note: _bounds(context, field),
      isRequired: field.required,
      child: field.isChoice
          ? LavkooListFieldWidget<String>(
              choices: <String, String>{
                for (final String option in field.options)
                  option: getTranslated('option_$option', context) ?? option,
              },
              chosen: controller.text.isEmpty ? null : controller.text,
              onChosen: (String? option) =>
                  setState(() => controller.text = option ?? ''),
            )
          : TextField(
              controller: controller,
              textInputAction: TextInputAction.next,
              keyboardType: field.isIdList ? TextInputType.number : null,
              decoration: InputDecoration(errorText: fault, errorMaxLines: 3),
            ),
    );
  }

  /// What the server will accept, said before it is typed rather than after.
  String? _bounds(BuildContext context, AutomationSettingField field) {
    if (field.isIdList) return getTranslated('comma_separated_ids', context);
    final double? min = field.min;
    final double? max = field.max;

    return switch ((min, max)) {
      (null, null) => null,
      (final double least, null) =>
        '${getTranslated('at_least', context)}: ${plainNumber(least)}',
      (null, final double most) =>
        '${getTranslated('at_most', context)}: ${plainNumber(most)}',
      (final double least, final double most) =>
        '${getTranslated('between', context)} ${plainNumber(least)} – ${plainNumber(most)}',
    };
  }

  Future<void> _save(AutomationController automation) async {
    final bool isKept = await automation.saveRule(<String, dynamic>{
      'name': _name.text.trim(),
      'trigger': _trigger,
      'action': _action,
      'trigger_settings': _typedInto(_ofTrigger),
      'action_settings': _typedInto(_ofAction),
      // Sent as lists, so that the server cleans and bounds them rather than parsing prose.
      'scope': _typedInto(_ofScope)
          .map((String key, String typed) => MapEntry<String, List<int>>(key, _ids(typed))),
      'max_actions_per_run': int.tryParse(_cap.text.trim()) ?? 50,
      'cooldown_minutes': int.tryParse(_cooldown.text.trim()) ?? 15,
    }, id: widget.rule?.id);

    if (isKept && mounted) Navigator.of(context).pop();
  }

  List<int> _ids(String text) => text
      .split(RegExp(r'[,\s]+'))
      .map((String part) => int.tryParse(part.trim()) ?? 0)
      .where((int id) => id > 0)
      .toList();

  Future<void> _askToDelete(AutomationController automation) =>
      LavkooAskWidget.show(
        context,
        title: getTranslated('delete_rule', context)!,
        note: getTranslated('delete_rule_keeps_its_history', context)!,
        action: getTranslated('delete', context)!,
        onYes: () async {
          final bool isGone = await automation.deleteRule(widget.rule!.id);
          if (isGone && mounted) Navigator.of(context).pop();
        },
      );
}

/// The safety class is the server's answer, shown where the choice is made rather than discovered when
/// saving is refused.
class _Safety extends StatelessWidget {
  const _Safety({required this.classification});

  final AutomationClassification classification;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? reason = classification.reason;
    final Color color =
        classification.isSafe ? palette.success : palette.warning;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <
          Widget>[
        Icon(
            classification.isSafe
                ? Icons.check_circle_outline_rounded
                : Icons.block_rounded,
            size: 20,
            color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                    getTranslated('automation_class_${classification.type}',
                        context)!,
                    style: LavkooType.label.copyWith(color: color)),
                if (reason != null)
                  Text(getTranslated(reason, context) ?? reason,
                      style: LavkooType.note.copyWith(
                          height: 1.5, color: palette.secondText)),
              ]),
        ),
      ]),
    );
  }
}
