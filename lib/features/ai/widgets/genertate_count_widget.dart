import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart' show Get;
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class GeneratesLeftCount extends StatelessWidget {
  const GeneratesLeftCount({super.key});

  @override
  Widget build(BuildContext context) {
    if (Provider.of<SplashController>(Get.context!, listen: false).configModel?.isAiFeatureActive != 1) return const SizedBox();

    return Consumer<AiController>(
      builder: (context, aiController, _) => LavkooPillWidget(
        text: '${aiController.genLimit} ${getTranslated('generates_left', context) ?? ''}',
        color: LavkooPalette.of(context).primary,
      ),
    );
  }
}
