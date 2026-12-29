import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_setting_plate.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_setting_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// ONE market's OPERATIONAL settings, and the changing of one (GCC-20 level 2, L2-5).
///
/// **The screen shows the scope, both halves of it.** Each setting carries the
/// server's own sentence about what it is for and its own longest value, and under
/// them the screen lists what this action deliberately CANNOT change and why --
/// the currency, the activation state, the legal entity, tax, and the rest. The
/// useful thing to tell an operator about a screen like this is what it will not
/// do, and the server is what says so: none of it is hard-coded here.
class PlatformAdminMarketSettingsScreen extends StatelessWidget {
  const PlatformAdminMarketSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final PlatformMarketSettingsPage? page = controller.marketSettings;

          return PlatformWatchedPage(
            controller: controller,
            load: controller.loadMarketSettings,
            isRead: page != null,
            failure: controller.marketSettingsFailure,
            chooseOneMarket: controller.marketSettingsNeedOneMarket
                ? getTranslated(
                    'platform_admin_market_settings_choose_market', context)
                : null,
            children: <Widget>[
              if (page != null) ...<Widget>[
                for (final PlatformMarketSettingModel setting in page.settings)
                  PlatformSettingPlate(
                    setting: setting,
                    onChange: controller.canChangeMarketSettings
                        ? () => PlatformSettingSheet.show(context, setting)
                        : null,
                  ),
                const SizedBox(height: 18),
                _LockedAway(page.notInScope),
              ],
            ],
          );
        },
      );
}

/// What this screen cannot change, as the SERVER lists it, and why.
class _LockedAway extends StatelessWidget {
  const _LockedAway(this.notInScope);

  final Map<String, String> notInScope;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
              getTranslated(
                  'platform_admin_market_settings_not_in_scope', context)!,
              style: LavkooType.title.copyWith(color: palette.text)),
          const SizedBox(height: 6),
          for (final MapEntry<String, String> entry in notInScope.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(Icons.lock_outline_rounded,
                          size: 18, color: palette.mutedText),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                                PlatformServerWords.settingNotHere(
                                    context, entry.key),
                                style: LavkooType.words(
                                        14.5, FontWeight.w700, palette.text)
                                    .copyWith(height: 1.4)),
                            Text(
                                PlatformServerWords.settingWhyNot(
                                    context, entry.key, entry.value),
                                style: LavkooType.note.copyWith(
                                    height: 1.5, color: palette.secondText)),
                          ]),
                    ),
                  ]),
            ),
        ]);
  }
}
