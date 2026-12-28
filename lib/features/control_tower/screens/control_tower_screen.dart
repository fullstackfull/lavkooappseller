import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/insight_action_handler.dart';
import 'package:syriacosmeticsmanger/features/control_tower/controllers/control_tower_controller.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/features/control_tower/widgets/control_tower_widgets.dart';
import 'package:syriacosmeticsmanger/features/control_tower/widgets/issue_card_widget.dart';
import 'package:syriacosmeticsmanger/features/control_tower/widgets/parts_of_the_shop_widget.dart';
import 'package:syriacosmeticsmanger/features/control_tower/widgets/tower_day_widget.dart';
import 'package:syriacosmeticsmanger/features/control_tower/widgets/tower_floor_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The wide view of the shop: the day so far, a window for each part of the shop, and under them the
/// floors of the tower, from what burns down to what has settled itself.
///
/// A floor with nothing on it is not drawn. An empty heading is a page taking room to say nothing, and
/// a seller learns to scroll past headings.
class ControlTowerScreen extends StatefulWidget {
  const ControlTowerScreen({super.key});

  @override
  State<ControlTowerScreen> createState() => _ControlTowerScreenState();
}

class _ControlTowerScreenState extends State<ControlTowerScreen> {
  String? _part;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ControlTowerController>().load();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            CustomAppBarWidget(title: getTranslated('control_tower', context)),
        body: Consumer<ControlTowerController>(
          builder: (BuildContext context, ControlTowerController tower, _) =>
              RefreshIndicator(
            onRefresh: tower.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: _parts(context, tower),
            ),
          ),
        ),
      );

  List<Widget> _parts(BuildContext context, ControlTowerController tower) {
    final DailyBriefingModel? briefing = tower.briefing;
    if (tower.isLoading && briefing == null && tower.tower == null) {
      return const <Widget>[
        LavkooBonesWidget(
            of: LavkooBones.stage,
            height: 250,
            count: 1,
            padding: EdgeInsets.zero),
        LavkooBonesWidget(
            of: LavkooBones.niches, count: 2, padding: EdgeInsets.zero),
        LavkooBonesWidget(height: 112, count: 3, padding: EdgeInsets.zero),
      ];
    }

    return <Widget>[
      if (briefing != null)
        TowerDayWidget(briefing: briefing).animateSectionEntrance(index: 0),
      if (tower.tower == null)
        LavkooUnreadWidget(why: tower.whyNotRead(), again: tower.load)
      else ...<Widget>[
        if (tower.tower!.health.isNotEmpty)
          PartsOfTheShopWidget(
            health: tower.tower!.health,
            chosen: _part,
            onChosen: (String? part) => setState(() => _part = part),
          ).animateSectionEntrance(index: 1),
        ..._floors(context, tower),
      ],
      if (briefing != null)
        TowerWaitingWidget(briefing: briefing).animateSectionEntrance(index: 3),
    ];
  }

  List<Widget> _floors(BuildContext context, ControlTowerController tower) {
    final List<TowerSectionModel> floors = <TowerSectionModel>[
      for (final TowerSectionModel floor in tower.sections)
        if (_part == null) floor else _onlyOf(_part!, floor),
    ].where((TowerSectionModel floor) => !floor.isEmpty).toList();

    if (floors.isEmpty) {
      // Nothing wrong is a real answer and the best one.
      return <Widget>[
        LavkooEmptyWidget(
            scene: LavkooScene.rings,
            title: getTranslated('all_done', context)!,
            note: getTranslated('nothing_needs_attention', context)),
      ];
    }

    return <Widget>[
      LavkooSectionTitleWidget(
          title: _part == null
              ? getTranslated('what_needs_you', context)!
              : getTranslated('domain_$_part', context) ?? _part!,
          padding: const EdgeInsets.only(top: 14, bottom: 14)),
      for (final (int at, TowerSectionModel floor) in floors.indexed)
        TowerFloorWidget(
          key: ValueKey<String>('${floor.key}$_part'),
          floor: floor,
          isLast: at == floors.length - 1,
          cases: <Widget>[
            for (final IssueModel issue in floor.issues)
              IssueCardWidget(
                issue: issue,
                isUpdating: tower.updatingIssueId == issue.id,
                onTap: () =>
                    InsightActionHandler.open(context, _asInsight(issue)),
                onStatus: (String status) => tower.setStatus(issue.id, status),
              ),
          ],
        ),
    ];
  }

  /// A floor with only the matters of one part of the shop, counted anew: the server counts the whole.
  TowerSectionModel _onlyOf(String part, TowerSectionModel floor) {
    final List<IssueModel> issues = floor.issues
        .where((IssueModel issue) => issue.category == part)
        .toList();
    return TowerSectionModel(
        key: floor.key,
        count: issues.length,
        affected: issues.length,
        issues: issues);
  }

  /// Both pages read the same store of matters and open the same records. Two ways of opening them
  /// would be two chances for one touch to lead to different places.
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
