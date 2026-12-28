import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/models/language_model.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// One language as an arched door with its greeting in its own script. Behind the door of the language in use there is light.
class LanguageWidget extends StatelessWidget {
  final LanguageModel languageModel;
  final LocalizationController localizationController;
  final int index;
  const LanguageWidget(
      {super.key,
      required this.languageModel,
      required this.localizationController,
      required this.index});

  static const double _height = 232;

  /// The first thing said in a language stands in that language, whichever one the app speaks.
  static const Map<String, String> _greetings = <String, String>{
    'ar': 'أهلًا',
    'en': 'Hello',
  };

  void _choose() {
    LavkooHaptics.selection();
    localizationController.setLanguage(
        Locale(AppConstants.languages[index].languageCode!,
            AppConstants.languages[index].countryCode),
        index);
  }

  @override
  Widget build(BuildContext context) {
    final bool isInUse = Localizations.localeOf(context).languageCode ==
        languageModel.languageCode;
    final LavkooPalette palette =
        isInUse ? LavkooPalette.dark : LavkooPalette.of(context);

    return Semantics(
      selected: isInUse,
      button: true,
      label: languageModel.languageName,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: _choose,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints room) =>
              AnimatedContainer(
            duration: LavkooMotion.of(context).duration,
            height: _height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(room.maxWidth / 2),
                  bottom: const Radius.circular(LavkooShape.inner)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isInUse
                    ? LavkooLight.of(context).stage
                    : <Color>[palette.surface, palette.surfaceAlt],
              ),
              border: Border.all(
                  color: isInUse ? palette.accent : palette.border,
                  width: isInUse ? 2 : 1),
            ),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const SizedBox(height: 26),
                  Text(_greetings[languageModel.languageCode] ?? '',
                      textDirection: languageModel.languageCode == 'ar'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: LavkooType.words(
                          36, FontWeight.w800, palette.text)),
                  const SizedBox(height: 4),
                  Text(languageModel.languageName!,
                      style: LavkooType.words(
                          16, FontWeight.w600, palette.secondText)),
                  const SizedBox(height: 18),
                  SizedBox.square(
                    dimension: 28,
                    child: isInUse
                        ? Icon(Icons.check_circle,
                            size: 28, color: palette.accent)
                        : null,
                  ),
                ]),
          ),
        ),
      ),
    );
  }
}
