import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/language/widgets/language_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';


class ChooseLanguageScreen extends StatelessWidget {
  const ChooseLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('language', context)),
      body: Consumer<LocalizationController>(
        builder: (context, localizationController, _) => ListView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          children: [
            const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: LavkooLogoWidget(height: 64))),
            Text(getTranslated('select_language', context)!, style: robotoBold.copyWith(fontSize: 20, color: palette.text)),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            for (int index = 0; index < localizationController.languages.length; index++)
              LanguageWidget(
                languageModel: localizationController.languages[index],
                localizationController: localizationController,
                index: index,
              ),
          ],
        ),
      ),
    );
  }
}
