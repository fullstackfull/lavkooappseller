import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/language/screens/change_language_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/widgets/choose_shipping_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/shipping_main_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/way_of_charging_picture.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/models/language_model.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How delivery is charged in the shop, and the language the app speaks.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const EdgeInsets _buttonPadding =
      EdgeInsets.symmetric(horizontal: 10);

  @override
  void initState() {
    super.initState();
    context.read<ShippingController>().getSelectedShippingMethodType(context);
  }

  void _openLanguages() {
    context.read<SplashController>().setFromSetting(true);
    _open(const ChooseLanguageScreen());
  }

  void _open(Widget page) => Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('settings', context)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: <Widget>[
          _delivery().animateSectionEntrance(index: 0),
          LavkooSectionTitleWidget(
            title: getTranslated('app_language', context)!,
            padding: const EdgeInsets.fromLTRB(4, 30, 4, 12),
          ).animateSectionEntrance(index: 1),
          _languages().animateSectionEntrance(index: 1),
        ],
      ),
    );
  }

  Widget _delivery() {
    final WayOfCharging? way = context
        .select((ShippingController shipping) => shipping.wayInUse);

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooStageNameWidget(getTranslated('shipping', context)!),
            const SizedBox(height: 14),
            Row(spacing: 18, children: <Widget>[
              WayOfChargingPicture(
                  way: way ?? WayOfCharging.order,
                  width: 148,
                  isLit: way != null),
              Expanded(
                child: Text(
                    way == null
                        ? getTranslated('shipping_setting_note', context)!
                        : getTranslated(way.wire, context)!,
                    style: way == null
                        ? LavkooType.note.copyWith(color: palette.secondText)
                        : LavkooType.words(
                                25, FontWeight.w800, palette.text)
                            .copyWith(height: 1.3)),
              ),
            ]),
            if (way != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(getTranslated(way.means, context)!,
                    style: LavkooType.note
                        .copyWith(height: 1.55, color: palette.secondText)),
              ),
            const SizedBox(height: 18),
            if (LavkooLetters.areLarge(context))
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: <Widget>[_toTheCharges(), _toAnotherWay()],
              )
            else
              Row(spacing: 10, children: <Widget>[
                Expanded(flex: 4, child: _toAnotherWay()),
                Expanded(flex: 5, child: _toTheCharges()),
              ]),
          ],
        );
      }),
    );
  }

  Widget _toAnotherWay() => OutlinedButton(
        style: OutlinedButton.styleFrom(padding: _buttonPadding),
        onPressed: () => showLavkooSheet<void>(
            context, (_) => const ChooseShippingDialogWidget()),
        child: Text(getTranslated('shipping_setting', context)!),
      );

  Widget _toTheCharges() => FilledButton(
        style: FilledButton.styleFrom(padding: _buttonPadding),
        onPressed: () => _open(const ShippingMainScreen()),
        child: Text(getTranslated('shipping_costs', context)!),
      );

  /// Every language in its own letters, the one that is spoken large.
  Widget _languages() {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String spoken = Localizations.localeOf(context).languageCode;

    return LavkooPaperWidget(
      onTap: _openLanguages,
      padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 10,
          children: <Widget>[
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 18,
              runSpacing: 4,
              children: <Widget>[
                for (final LanguageModel language
                    in context.watch<LocalizationController>().languages)
                  Text(language.languageName ?? '',
                      style: language.languageCode == spoken
                          ? LavkooType.words(25, FontWeight.w800, palette.text)
                          : LavkooType.words(
                              16, FontWeight.w500, palette.mutedText)),
              ],
            ),
            Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
              Flexible(
                child: Text(getTranslated('choose_language', context)!,
                    style: LavkooType.label.copyWith(color: palette.primary)),
              ),
              Icon(Icons.chevron_right_rounded, size: 22, color: palette.primary),
            ]),
          ],
        ),
      ),
    );
  }
}
