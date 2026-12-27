import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/controllers/automation_controller.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/features/automation/screens/automation_rule_form_screen.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/automation_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';

/// The seller's rules, and everything those rules have done to the shop.
///
/// Two tabs rather than one screen: writing a rule and auditing what rules did
/// are different jobs done at different times, and a seller checking a change
/// they did not make should not have to scroll past a form to find it.
class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<AutomationController>(context, listen: false).load(),
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('automation', context)),
      body: Column(children: [
        TabBar(
          controller: _tabs,
          labelColor: palette.primary,
          unselectedLabelColor: palette.mutedText,
          indicatorColor: palette.primary,
          dividerColor: palette.border,
          labelStyle: robotoBold.copyWith(fontSize: 14.5),
          unselectedLabelStyle: robotoMedium.copyWith(fontSize: 14.5),
          tabs: [
            Tab(text: getTranslated('rules', context)),
            Tab(text: getTranslated('what_automation_did', context)),
          ],
        ),
        Expanded(
          child: Consumer<AutomationController>(
            builder: (context, automation, _) {
              if (automation.isLoading) {
                return const LavkooBonesWidget(height: 180, count: 3, padding: EdgeInsets.all(16));
              }

              return TabBarView(controller: _tabs, children: [
                _rules(context, automation),
                _activity(context, automation),
              ]);
            },
          ),
        ),
        LavkooBottomBarWidget(children: [
          FilledButton.icon(
            onPressed: () => _openForm(context, null),
            icon: const Icon(Icons.add_rounded),
            label: Text(getTranslated('new_rule', context) ?? ''),
          ),
        ]),
      ]),
    );
  }

  Widget _rules(BuildContext context, AutomationController automation) => RefreshIndicator(
    onRefresh: automation.load,
    child: automation.rules.isEmpty && automation.whyNotRead('rules') != null
        ? LavkooUnreadWidget(why: automation.whyNotRead('rules'), again: automation.load)
        : automation.rules.isEmpty
        ? _empty(Icons.auto_mode_outlined, 'no_rules_yet', 'rules_explained')
        : ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            itemCount: automation.rules.length,
            itemBuilder: (context, index) {
              final AutomationRuleModel rule = automation.rules[index];

              return AutomationRuleCardWidget(
                rule: rule,
                isBusy: automation.isBusy,
                onTap: () => _openForm(context, rule),
                onPreview: () => _showPreview(context, automation, rule),
                onRun: () => automation.runRule(rule.id),
                onStatus: (status) => automation.setStatus(rule.id, status),
              ).animateListEntrance(index);
            },
          ),
  );

  Widget _activity(BuildContext context, AutomationController automation) => RefreshIndicator(
    onRefresh: () => automation.loadActivity(),
    child: automation.activity.isEmpty && automation.whyNotRead('activity') != null
        ? LavkooUnreadWidget(why: automation.whyNotRead('activity'), again: automation.load)
        : automation.activity.isEmpty
        ? _empty(Icons.history_rounded, 'automation_has_done_nothing_yet', 'automation_trail_explained')
        : ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            itemCount: automation.activity.length,
            itemBuilder: (context, index) {
              final AutomationActivityModel row = automation.activity[index];

              return AutomationActivityTileWidget(
                activity: row,
                isBusy: automation.isBusy,
                onRevert: () => automation.revert(row.id),
              );
            },
          ),
  );

  Widget _empty(IconData icon, String title, String body) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 96, 32, 32),
      children: [
        Icon(icon, size: 48, color: palette.primary),
        const SizedBox(height: 16),
        Text(getTranslated(title, context) ?? '',
            textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: 17, color: palette.text)),
        const SizedBox(height: 8),
        Text(getTranslated(body, context) ?? '',
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(fontSize: 14, height: 1.7, color: palette.mutedText)),
      ],
    );
  }

  Future<void> _openForm(BuildContext context, AutomationRuleModel? rule) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AutomationRuleFormScreen(rule: rule),
    ));
  }

  /// The preview is a sheet rather than a screen: it answers one question and
  /// the seller goes straight back to the rule they asked it about.
  Future<void> _showPreview(
    BuildContext context,
    AutomationController automation,
    AutomationRuleModel rule,
  ) async {
    automation.loadPreview(rule.id);

    await showLavkooSheet<void>(
      context,
      (_) => Consumer<AutomationController>(
        builder: (context, live, __) => LavkooSheetWidget(
          title: rule.name,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated('preview_changes_nothing', context) ?? '',
                style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: LavkooPalette.of(context).mutedText)),
            const SizedBox(height: 16),
            if (live.preview == null)
              const SizedBox(height: 150, child: LavkooBonesWidget(height: 40, count: 3, padding: EdgeInsets.zero))
            else
              AutomationPreviewWidget(preview: live.preview!),
          ]),
        ),
      ),
    );

    automation.clearPreview();
  }
}
