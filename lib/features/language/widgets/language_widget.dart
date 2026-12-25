import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/models/language_model.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class LanguageWidget extends StatelessWidget {
  final LanguageModel languageModel;
  final LocalizationController localizationController;
  final int index;
  const LanguageWidget({super.key, required this.languageModel, required this.localizationController, required this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isChosen = localizationController.languageIndex == index;

    return Semantics(
      selected: isChosen,
      button: true,
      child: LavkooCardWidget(
        margin: const EdgeInsets.only(bottom: 12),
        borderColor: isChosen ? palette.primary : null,
        onTap: () => localizationController.setLanguage(Locale(
          AppConstants.languages[index].languageCode!,
          AppConstants.languages[index].countryCode,
        ), index),
        child: Row(children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: palette.surfaceAlt,
            child: ExcludeSemantics(
              child: Text(languageModel.languageCode == 'ar' ? 'ع' : 'En', style: robotoBold.copyWith(fontSize: 15, color: palette.primary)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(languageModel.languageName!, style: robotoMedium.copyWith(fontSize: 16, color: palette.text))),
          Icon(isChosen ? Icons.check_circle_rounded : Icons.circle_outlined, color: isChosen ? palette.primary : palette.border),
        ]),
      ),
    );
  }
}
