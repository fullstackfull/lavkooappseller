import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/action_center/controllers/action_center_controller.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/action_center_widgets.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/insight_action_handler.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';

/// Everything waiting for the seller, in one list, worst first.
///
/// Before this each screen counted its own problems and none of them agreed: the
/// dashboard knew about unchecked orders, the stock page about low stock, the
/// scorecard about breaches, and nothing told a seller what to do first. This
/// reads the one insight store, so home and this list cannot contradict each
/// other.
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
        Provider.of<ActionCenterController>(context, listen: false).getInsights(clearSeverity: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('action_center', context)),
      body: Consumer<ActionCenterController>(builder: (context, actions, _) {
        final List<SellerInsightModel> insights = actions.insights;

        return Column(children: [
          const SizedBox(height: 6),
          InsightSeverityFilterWidget(
            selected: actions.severity,
            counts: actions.actionCenter?.counts ?? const <String, int>{},
            onChanged: (severity) => severity == null
                ? actions.getInsights(clearSeverity: true)
                : actions.getInsights(severity: severity),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => actions.getInsights(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  if (insights.isEmpty)
                    actions.isLoading
                        ? const LavkooBonesWidget(height: 84, count: 6, padding: EdgeInsets.zero)
                        // An empty Action Center is a good day, not a broken screen.
                        : LavkooEmptyWidget(
                            scene: LavkooScene.rings,
                            title: getTranslated('all_done', context)!,
                            note: getTranslated('nothing_needs_attention', context),
                            padding: const EdgeInsets.fromLTRB(32, 96, 32, 40),
                          ),
                  for (final (int index, SellerInsightModel insight) in insights.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InsightCardWidget(
                        insight: insight,
                        onTap: () => InsightActionHandler.open(context, insight),
                        onDismiss: insight.dismissible ? () => actions.dismiss(insight.id) : null,
                      ),
                    ).animateListEntrance(index),
                ],
              ),
            ),
          ),
        ]);
      }),
    );
  }
}
