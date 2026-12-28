import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/language/widgets/language_widget.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Two doors beside each other, each greeting in its own script: the page changes its language and its side the moment one is
/// chosen.
class ChooseLanguageScreen extends StatelessWidget {
  const ChooseLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('language', context)),
        body: Consumer<LocalizationController>(
          builder: (BuildContext context, LocalizationController kept, _) =>
              SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(getTranslated('select_language', context)!,
                      style: LavkooType.pageTitle.copyWith(
                          height: 1.3, color: LavkooPalette.of(context).text)),
                  const SizedBox(height: 24),
                  // The doors keep their places when the side of the page changes, so what was touched stays under the finger.
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Row(spacing: 14, children: <Widget>[
                      for (int at = 0; at < kept.languages.length; at++)
                        Expanded(
                          child: LanguageWidget(
                              languageModel: kept.languages[at],
                              localizationController: kept,
                              index: at),
                        ),
                    ]),
                  ),
                ]),
          ),
        ),
      );
}
