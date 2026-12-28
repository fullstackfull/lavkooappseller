import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/automation/controllers/automation_controller.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/features/automation/screens/automation_rule_form_screen.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/automation_rule_card_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/automation_widgets.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_machine_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The seller's rules, and beside them everything the rules have done to the shop. Writing a rule and
/// looking up what one did are two jobs done at different times, so each has its page.
class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        Provider.of<AutomationController>(context, listen: false).load());
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _openForm(AutomationRuleModel? rule) =>
      Navigator.of(context).push<void>(MaterialPageRoute<void>(
          builder: (_) => AutomationRuleFormScreen(rule: rule)));

  /// A sheet and not a page: it answers one question, and the seller goes straight back to the rule it
  /// was asked about.
  Future<void> _showPreview(AutomationRuleModel rule) async {
    final AutomationController automation =
        Provider.of<AutomationController>(context, listen: false);
    automation.loadPreview(rule.id);
    await showLavkooSheet<void>(context, (_) => _PreviewSheet(rule: rule));
    automation.clearPreview();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('automation', context)),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: ListenableBuilder(
            listenable: _tabs,
            builder: (_, __) => LavkooSegmentsWidget<int>(
              segments: <int, String>{
                0: getTranslated('rules', context)!,
                1: getTranslated('what_automation_did', context)!,
              },
              chosen: _tabs.index,
              onChosen: _tabs.animateTo,
            ),
          ),
        ),
        Expanded(
          child: Consumer<AutomationController>(
            builder: (_, AutomationController automation, __) =>
                TabBarView(controller: _tabs, children: <Widget>[
              _Rules(
                  automation: automation,
                  onOpen: _openForm,
                  onPreview: _showPreview),
              _Trail(automation: automation),
            ]),
          ),
        ),
        LavkooBottomBarWidget(children: <Widget>[
          FilledButton.icon(
            onPressed: () => _openForm(null),
            icon: const Icon(Icons.add_rounded),
            label: Text(getTranslated('new_rule', context)!),
          ),
        ]),
      ]),
    );
  }
}

/// Every rule of the shop. Before the first one stands what a rule looks like.
class _Rules extends StatelessWidget {
  const _Rules(
      {required this.automation,
      required this.onOpen,
      required this.onPreview});

  final AutomationController automation;
  final ValueChanged<AutomationRuleModel> onOpen;
  final ValueChanged<AutomationRuleModel> onPreview;

  @override
  Widget build(BuildContext context) {
    final List<AutomationRuleModel> rules = automation.rules;
    if (automation.isLoading && rules.isEmpty) {
      return const LavkooBonesWidget(
          height: 260, count: 2, padding: EdgeInsets.fromLTRB(16, 4, 16, 0));
    }
    if (rules.isEmpty) {
      return LavkooUnreadWidget(
          why: automation.whyNotRead('rules'),
          again: automation.load,
          waiting: const _NoRules());
    }

    return RefreshIndicator(
      onRefresh: automation.load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 4, bottom: 10),
        itemCount: rules.length,
        itemBuilder: (_, int index) {
          final AutomationRuleModel rule = rules[index];

          return AutomationRuleCardWidget(
            key: ValueKey<int>(rule.id),
            rule: rule,
            isBusy: automation.isBusy,
            onTap: () => onOpen(rule),
            onPreview: () => onPreview(rule),
            onRun: () => automation.runRule(rule.id),
            onStatus: (String status) => automation.setStatus(rule.id, status),
          );
        },
      ),
    );
  }
}

class _NoRules extends StatelessWidget {
  const _NoRules();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ListView(
        padding: const EdgeInsets.fromLTRB(32, 56, 32, 32),
        children: <Widget>[
          const RuleMachineWidget(trigger: 'low_stock', action: 'hide_listing'),
          const SizedBox(height: 32),
          Text(getTranslated('no_rules_yet', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.words(20, FontWeight.w800, palette.text)),
          const SizedBox(height: 8),
          Text(getTranslated('rules_explained', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.note
                  .copyWith(height: 1.7, color: palette.mutedText)),
        ]);
  }
}

/// Everything the rules did, day after day.
class _Trail extends StatelessWidget {
  const _Trail({required this.automation});

  final AutomationController automation;

  String _dayOf(BuildContext context, AutomationActivityModel row) {
    final DateTime? moment = DateTime.tryParse(row.createdAt ?? '')?.toLocal();

    return moment == null ? '' : DayNames.near(context, moment);
  }

  @override
  Widget build(BuildContext context) {
    final List<AutomationActivityModel> rows = automation.activity;
    if (automation.isLoading && rows.isEmpty) {
      return const LavkooBonesWidget(of: LavkooBones.row, count: 6);
    }
    if (rows.isEmpty) {
      return LavkooUnreadWidget(
        why: automation.whyNotRead('activity'),
        again: automation.load,
        waiting: LavkooEmptyWidget(
            scene: LavkooScene.hourglass,
            title:
                getTranslated('automation_has_done_nothing_yet', context)!,
            note: getTranslated('automation_trail_explained', context)),
      );
    }
    final List<String> days = <String>[
      for (final AutomationActivityModel row in rows) _dayOf(context, row),
    ];

    return RefreshIndicator(
      onRefresh: automation.loadActivity,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 12, 20),
        itemCount: rows.length,
        itemBuilder: (_, int index) {
          final bool isFirstOfDay = index == 0 || days[index - 1] != days[index];
          final bool isLastOfDay =
              index == rows.length - 1 || days[index + 1] != days[index];

          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (isFirstOfDay && days[index].isNotEmpty)
                  Padding(
                    padding:
                        EdgeInsets.only(top: index == 0 ? 6 : 22, bottom: 12),
                    child: Text(days[index],
                        style: LavkooType.title.copyWith(
                            color: LavkooPalette.of(context).text)),
                  ),
                AutomationActivityTileWidget(
                  activity: rows[index],
                  isBusy: automation.isBusy,
                  on: isLastOfDay ? LavkooRoadOn.ends : LavkooRoadOn.travelled,
                  onRevert: () => automation.revert(rows[index].id),
                ),
              ]);
        },
      ),
    );
  }
}

/// What a rule would do, asked of the server while the sheet is open.
class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.rule});

  final AutomationRuleModel rule;

  @override
  Widget build(BuildContext context) => Consumer<AutomationController>(
        builder: (BuildContext context, AutomationController automation, _) =>
            LavkooSheetWidget(
          title: rule.name,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(getTranslated('preview_changes_nothing', context)!,
                    style: LavkooType.note.copyWith(
                        height: 1.6,
                        color: LavkooPalette.of(context).mutedText)),
                const SizedBox(height: 18),
                if (automation.preview == null)
                  LavkooUnreadWidget(
                      why: automation.whyNotRead('preview'),
                      again: () => automation.loadPreview(rule.id),
                      waiting: const LavkooBonesWidget(
                          of: LavkooBones.row, count: 3))
                else
                  AutomationPreviewWidget(preview: automation.preview!),
              ]),
        ),
      );
}
