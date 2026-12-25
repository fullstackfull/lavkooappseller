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
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
                    backgroundColor: palette.error,
                    textColor: palette.onPrimary,
                    label: Text('${actions.urgentCount}'),
                  )
                : null,
            onViewAll: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ActionCenterScreen())),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ...preview.map((insight) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InsightCardWidget(
                      insight: insight,
                      onTap: () => InsightActionHandler.open(context, insight),
                    ),
                  )),

              if (remaining > 0)
                Text('+$remaining ${getTranslated('more_waiting', context) ?? ''}',
                    style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall, color: palette.mutedText)),
            ]),
          ),
        ]);
      },
    );
  }
}
