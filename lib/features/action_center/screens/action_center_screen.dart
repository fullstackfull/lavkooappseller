import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/action_center/controllers/action_center_controller.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/urgency_lamps_widget.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/work_to_do_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Everything that waits for the seller as a block of work: a leaf for every kind of deed, the most
/// pressing first, and on it a line for every order, article or paper.
///
/// An empty list is a real answer. Nothing here is produced to fill the screen.
class ActionCenterScreen extends StatefulWidget {
  const ActionCenterScreen({super.key});

  @override
  State<ActionCenterScreen> createState() => _ActionCenterScreenState();
}

class _ActionCenterScreenState extends State<ActionCenterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ActionCenterController>().getInsights(clearSeverity: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            CustomAppBarWidget(title: getTranslated('action_center', context)),
        body: Consumer<ActionCenterController>(
          builder: (BuildContext context, ActionCenterController actions, _) =>
              RefreshIndicator(
            onRefresh: actions.getInsights,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: _parts(context, actions),
            ),
          ),
        ),
      );

  List<Widget> _parts(BuildContext context, ActionCenterController actions) {
    if (actions.actionCenter == null) {
      return <Widget>[
        LavkooUnreadWidget(
          why: actions.whyNotRead(),
          again: () => actions.getInsights(clearSeverity: true),
          waiting: const Column(children: <Widget>[
            LavkooBonesWidget(
                of: LavkooBones.stage,
                height: 250,
                count: 1,
                padding: EdgeInsets.zero),
            LavkooBonesWidget(height: 150, count: 3, padding: EdgeInsets.zero),
          ]),
        ),
      ];
    }
    final List<List<SellerInsightModel>> leaves = _leaves(actions.insights);

    return <Widget>[
      UrgencyLampsWidget(
        chosen: actions.severity,
        counts: actions.actionCenter!.counts,
        onChosen: (String? severity) => severity == null
            ? actions.getInsights(clearSeverity: true)
            : actions.getInsights(severity: severity),
      ),
      const SizedBox(height: 18),
      if (leaves.isEmpty && !actions.isLoading)
        LavkooEmptyWidget(
          scene: LavkooScene.rings,
          title: getTranslated('all_done', context)!,
          note: getTranslated('nothing_needs_attention', context),
        ),
      for (final (int at, List<SellerInsightModel> leaf) in leaves.indexed)
        WorkToDoWidget(
          key: ValueKey<String>(leaf.first.title),
          lines: leaf,
          onHide: (SellerInsightModel line) => actions.dismiss(line.id),
        ).animateListEntrance(at),
    ];
  }

  /// The same matter of many orders or goods belongs on one leaf. The leaves lie in the order of the
  /// server, whose first line is the worst.
  List<List<SellerInsightModel>> _leaves(List<SellerInsightModel> waiting) {
    final Map<String, List<SellerInsightModel>> byMatter =
        <String, List<SellerInsightModel>>{};
    for (final SellerInsightModel line in waiting) {
      byMatter.putIfAbsent(line.title, () => <SellerInsightModel>[]).add(line);
    }
    return byMatter.values.toList();
  }
}
