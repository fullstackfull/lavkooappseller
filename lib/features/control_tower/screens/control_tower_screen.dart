import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/insight_action_handler.dart';
import 'package:syriacosmeticsmanger/features/control_tower/controllers/control_tower_controller.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/features/control_tower/widgets/control_tower_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';

/// What is wrong, arranged by when it needs doing.
///
/// Not the Action Center, which is one flat list, and not Home, which reports
/// how the business is going. This answers a different question — what should I
/// do next — and the sections are the answer rather than a way of organising
/// one.
///
/// A section with nothing in it is not rendered. An empty heading is the screen
/// taking up space to say nothing, and a seller learns to scroll past headings.
class ControlTowerScreen extends StatefulWidget {
  const ControlTowerScreen({super.key});

  @override
  State<ControlTowerScreen> createState() => _ControlTowerScreenState();
}

class _ControlTowerScreenState extends State<ControlTowerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<ControlTowerController>(context, listen: false).load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('control_tower', context)),
      body: Consumer<ControlTowerController>(builder: (context, tower, _) {
        final List<TowerSectionModel> sections = tower.sections;
        final DailyBriefingModel? briefing = tower.briefing;
        final bool isWaiting = tower.isLoading && briefing == null && sections.isEmpty;

        return RefreshIndicator(
          onRefresh: tower.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: isWaiting
                ? const [LavkooBonesWidget(height: 112, count: 5, padding: EdgeInsets.zero)]
                : [
                    if (briefing != null) TowerDayWidget(briefing: briefing).animateSectionEntrance(index: 0),
                    if (sections.isEmpty && tower.whyNotRead() != null)
                      LavkooUnreadWidget(why: tower.whyNotRead(), again: tower.load)
                    else if (sections.isEmpty && !tower.isLoading)
                      // Nothing wrong is a real answer and the best one.
                      LavkooNoticeWidget(
                        icon: Icons.check_circle_outline_rounded,
                        color: LavkooPalette.of(context).success,
                        child: Text(getTranslated('nothing_needs_attention', context)!),
                      ),
                    for (final TowerSectionModel section in sections)
                      _section(context, tower, section).animateSectionEntrance(index: 1),
                    if (briefing != null) TowerWaitingWidget(briefing: briefing).animateSectionEntrance(index: 2),
                    if (tower.tower?.health.isNotEmpty ?? false)
                      DomainHealthWidget(health: tower.tower!.health).animateSectionEntrance(index: 3),
                  ],
          ),
        );
      }),
    );
  }

  Widget _section(BuildContext context, ControlTowerController tower, TowerSectionModel section) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      LavkooSectionTitleWidget(
        title: getTranslated('tower_${section.key}', context) ?? section.key,
        padding: const EdgeInsetsDirectional.only(start: 4, top: 8, bottom: 10),
        // The number a seller acts on: how many things, not how many rows.
        trailing: Text(
            section.affected > section.count
                ? '${getTranslated('affected', context)}: ${section.affected}'
                : '${section.count}',
            style: robotoBold.copyWith(fontSize: 14, color: palette.mutedText)),
      ),
      for (final IssueModel issue in section.issues)
        IssueCardWidget(
          issue: issue,
          isUpdating: tower.updatingIssueId == issue.id,
          onTap: () => InsightActionHandler.open(context, _asInsight(issue)),
          onStatus: (status) => tower.setStatus(issue.id, status),
        ),
      if (section.count > section.issues.length)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
          child: Text('+${section.count - section.issues.length} ${getTranslated('more_waiting', context)}',
              style: robotoRegular.copyWith(fontSize: 13.5, color: palette.mutedText)),
        ),
      const SizedBox(height: 6),
    ]);
  }

  /// Reuse the Action Center's navigation rather than writing a second one.
  ///
  /// Both surfaces read the same issue store and both open the same records; two
  /// handlers would be two chances for the same tap to land somewhere different.
  SellerInsightModel _asInsight(IssueModel issue) => SellerInsightModel(
        id: issue.id,
        type: issue.type,
        severity: issue.severity,
        title: issue.title,
        body: issue.body,
        entityType: issue.entityType,
        entityId: issue.entityId,
        actionKey: issue.actionKey,
        actionParams: issue.actionParams,
        dismissible: issue.dismissible,
      );
}
