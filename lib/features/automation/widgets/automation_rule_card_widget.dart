import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_machine_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One rule: what it watches, what it then does, and what has come of it so far. The button on its wire
/// switches it off and on.
class AutomationRuleCardWidget extends StatelessWidget {
  const AutomationRuleCardWidget({
    super.key,
    required this.rule,
    required this.onTap,
    required this.onPreview,
    required this.onRun,
    required this.onStatus,
    this.isBusy = false,
  });

  final AutomationRuleModel rule;
  final VoidCallback onTap;
  final VoidCallback onPreview;
  final VoidCallback onRun;

  /// Hears `active` or `paused`.
  final ValueChanged<String> onStatus;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      onTap: onTap,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Name(rule: rule),
            const SizedBox(height: 14),
            RuleMachineWidget(
              trigger: rule.trigger,
              action: rule.action,
              state: RuleState.of(rule),
              runs: rule.runCount,
              heart: _Heart(rule: rule, isBusy: isBusy, onStatus: onStatus),
              triggerNotes: RuleWords.ofTrigger(context, rule.triggerSettings,
                  isNarrowed: rule.isNarrowed),
              actionNotes: RuleWords.ofAction(context, rule.actionSettings),
            ),
            ..._warnings(context, palette),
            const SizedBox(height: 14),
            const LavkooDottedLineWidget(),
            const SizedBox(height: 10),
            _SoFar(rule: rule),
            const SizedBox(height: 4),
            _Acts(
                onPreview: isBusy ? null : onPreview,
                onRun: isBusy ? null : onRun,
                mayRun: !rule.isSuspended),
          ]),
    );
  }

  List<Widget> _warnings(BuildContext context, LavkooPalette palette) =>
      <Widget>[
        for (final (String words, Color color) in <(String, Color)>[
          if (rule.isSuspended && rule.suspensionReason != null)
            (rule.suspensionReason!, palette.error),
          if (rule.isStoppedByMarketplace)
            (
              'only_the_marketplace_can_start_this_rule_again',
              palette.secondText
            ),
          if (rule.hasNeverActed)
            ('rule_has_never_changed_anything', palette.secondText),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(getTranslated(words, context) ?? words,
                style: LavkooType.note.copyWith(height: 1.5, color: color)),
          ),
      ];
}

class _Name extends StatelessWidget {
  const _Name({required this.rule});

  final AutomationRuleModel rule;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: Text(rule.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: LavkooType.title.copyWith(height: 1.4, color: palette.text)),
      ),
      const SizedBox(width: 10),
      LavkooPillWidget(
        text:
            getTranslated('rule_status_${rule.status}', context) ?? rule.status,
        color: switch (RuleState.of(rule)) {
          RuleState.working => palette.success,
          RuleState.resting => palette.mutedText,
          RuleState.stopped => palette.error,
        },
      ),
    ]);
  }
}

/// Switches the rule off and on. One that the marketplace stopped is not the seller's to start.
class _Heart extends StatelessWidget {
  const _Heart(
      {required this.rule, required this.isBusy, required this.onStatus});

  final AutomationRuleModel rule;
  final bool isBusy;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    if (rule.isStoppedByMarketplace) {
      return ExcludeSemantics(
        child: Icon(Icons.lock_outline_rounded,
            size: 24, color: LavkooPalette.of(context).errorMark),
      );
    }

    return LavkooRoundButtonWidget(
      icon: rule.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
      look: rule.isActive ? LavkooRoundLook.quiet : LavkooRoundLook.lamp,
      size: LavkooShape.touch,
      label: getTranslated(
          rule.isActive
              ? 'pause'
              : rule.isSuspended
                  ? 'restart_rule'
                  : 'resume',
          context)!,
      onTap:
          isBusy ? null : () => onStatus(rule.isActive ? 'paused' : 'active'),
    );
  }
}

/// What the rule has done until today.
class _SoFar extends StatelessWidget {
  const _SoFar({required this.rule});

  final AutomationRuleModel rule;

  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Expanded(
            child:
                _Fact(name: 'changes_made', figure: rule.appliedCount.grouped)),
        Expanded(
            child: _Fact(name: 'times_run', figure: rule.runCount.grouped)),
        Expanded(
            child: _Fact(
                name: 'last_run',
                day: rule.lastRunAt == null
                    ? '—'
                    : DayNames.day(context, rule.lastRunAt))),
      ]);
}

class _Fact extends StatelessWidget {
  const _Fact({required this.name, this.figure, this.day});

  final String name;
  final String? figure;
  final String? day;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated(name, context)!,
                style: LavkooType.note
                    .copyWith(fontSize: 13, color: palette.mutedText)),
            if (figure != null)
              LavkooFigureText(figure!,
                  size: 18, weight: 400, color: palette.text)
            else
              Text(day!,
                  style: LavkooType.note.copyWith(
                      fontSize: 14, height: 1.4, color: palette.text)),
          ]),
    );
  }
}

class _Acts extends StatelessWidget {
  const _Acts(
      {required this.onPreview, required this.onRun, required this.mayRun});

  final VoidCallback? onPreview;
  final VoidCallback? onRun;
  final bool mayRun;

  @override
  Widget build(BuildContext context) =>
      Wrap(alignment: WrapAlignment.spaceBetween, children: <Widget>[
        TextButton.icon(
          onPressed: onPreview,
          icon: const Icon(Icons.visibility_outlined, size: 18),
          label: Text(getTranslated('preview', context)!),
        ),
        if (mayRun)
          TextButton.icon(
            onPressed: onRun,
            icon: const Icon(Icons.bolt_rounded, size: 18),
            label: Text(getTranslated('run_now', context)!),
          ),
      ]);
}
