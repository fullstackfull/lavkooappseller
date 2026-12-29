import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/widgets/setup_steps_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// How far a new shop has come with its set-up, until the last step is done.
class SetupStepsCardWidget extends StatelessWidget {
  const SetupStepsCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ShopModel? shop = context.watch<ShopController>().shopModel;
    final int left = shop?.setupStepsLeft.length ?? 0;
    if (left == 0) return const SizedBox.shrink();
    final int steps = shop!.setupGuideApp!.length;

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: EdgeInsets.zero,
      child: LavkooRowWidget(
        leading: const SetupRingWidget(),
        title: getTranslated('setup_start_your_selling', context)!,
        note: getTranslated('steps_done', context)!
            .replaceFirst('{done}', '${steps - left}')
            .replaceFirst('{all}', '$steps'),
        onTap: () => openTheSetupSteps(context),
      ),
    );
  }
}
