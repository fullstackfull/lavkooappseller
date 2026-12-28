import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/action_center/controllers/action_center_controller.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/screens/action_center_screen.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/action_center_widgets.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/insight_action_handler.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What needs attention, at the top of the home feed.
///
/// It disappears entirely when nothing is waiting rather than showing a cheerful
/// empty state. A card that is always there stops being read; one that only
/// appears when something is wrong is worth looking at.
class ActionCenterCardWidget extends StatelessWidget {
  /// How many insights to name before the card stops listing and starts counting.
  static const int _previewCount = 3;

  const ActionCenterCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ActionCenterController>(
      builder: (context, actions, _) {
        final List<SellerInsightModel> insights = actions.insights;
        if (insights.isEmpty) return const SizedBox();

        final List<SellerInsightModel> preview = insights.take(_previewCount).toList();
        final int remaining = insights.length - preview.length;

        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooSectionTitleWidget(
            title: getTranslated('action_center', context) ?? '',
            trailing: actions.urgentCount > 0
                ? Badge(
                    backgroundColor: palette.badge,
                    textColor: palette.onBadge,
                    label: Text('${actions.urgentCount}'),
                  )
                : null,
            onViewAll: () => _openAll(context),
          ),
          LavkooCardWidget(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              for (final (int index, SellerInsightModel insight) in preview.indexed) ...[
                if (index > 0) const Divider(height: 1, indent: 66),
                InsightRowWidget(
                  insight: insight,
                  onTap: () => InsightActionHandler.open(context, insight),
                ),
              ],

              if (remaining > 0) ...[
                const Divider(height: 1, indent: 66),
                InkWell(
                  onTap: () => _openAll(context),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(66, 14, 16, 14),
                    child: Row(children: [
                      Expanded(
                        child: Text('+$remaining ${getTranslated('more_waiting', context) ?? ''}',
                            style: LavkooType.label.copyWith(color: palette.warning)),
                      ),
                      Icon(Icons.chevron_right_rounded, size: 20, color: palette.mutedText),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ]);
      },
    );
  }

  void _openAll(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const ActionCenterScreen()));
}
