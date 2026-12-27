import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller,
          Widget? child) {
        if (controller.marketSettingsNeedOneMarket) {
          return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: <Widget>[
            PlatformMarketSelector(controller: controller, onChanged: controller.loadMarketSettings),
            PlatformAdminEmpty(icon: Icons.public_rounded, text: getTranslated(
                  'platform_admin_market_settings_choose_market', context)!),
          ]);
        }

        final PlatformMarketSettingsPage? page = controller.marketSettings;
        final PlatformAdminFailure? failure = controller.marketSettingsFailure;

        if (page == null && failure != null) {
          return SizedBox(
            height: 320,
            child: PlatformAdminFailureView(
              failure: failure,
              onRetry: () => controller.loadMarketSettings(force: true),
            ),
          );
        }
        if (page == null) {
          return const SizedBox(height: 320, child: PlatformAdminLoader());
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadMarketSettings(force: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: <Widget>[
              PlatformMarketSelector(controller: controller, onChanged: controller.loadMarketSettings),
              const SizedBox(height: 16),
              if (failure != null) ...<Widget>[
                PlatformAdminFailureBanner(failure: failure),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              if (controller.changeSettingFailure != null) ...<Widget>[
                PlatformAdminFailureBanner(
                    failure: controller.changeSettingFailure!),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              ...page.settings.map((PlatformMarketSettingModel setting) =>
                  _SettingTile(setting: setting)),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              _outOfScope(context, page),
              const SizedBox(height: Dimensions.paddingSizeLarge),
            ],
          ),
        );
      },
    );
  }

  /// What this screen cannot change, as the SERVER lists it, and why.
  Widget _outOfScope(BuildContext context, PlatformMarketSettingsPage page) =>
      PlatformAdminPanel(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                getTranslated(
                    'platform_admin_market_settings_not_in_scope', context)!,
                style:
                    robotoMedium.copyWith(fontSize: 15),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              ...page.notInScope.entries
                  .map((MapEntry<String, String> entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          '${PlatformServerWords.settingNotHere(context, entry.key)} — ${PlatformServerWords.settingWhyNot(context, entry.key, entry.value)}',
                          style: robotoRegular.copyWith(
                              fontSize: 13.5,
                              color: Theme.of(context).hintColor),
                        ),
                      )),
            ]),
      );
}

/// One setting: what it is for, what it says now, and a box to change it with.
class _SettingTile extends StatefulWidget {
  final PlatformMarketSettingModel setting;

  const _SettingTile({required this.setting});

  @override
  State<_SettingTile> createState() => _SettingTileState();
}

class _SettingTileState extends State<_SettingTile> {
  late final TextEditingController _value =
      TextEditingController(text: widget.setting.value ?? '');

  @override
  void didUpdateWidget(covariant _SettingTile old) {
    super.didUpdateWidget(old);

    // The server's value is the truth after a change; an operator who is not typing
    // in this box should see what the market now holds.
    if (old.setting.value != widget.setting.value &&
        !FocusScope.of(context).hasFocus) {
      _value.text = widget.setting.value ?? '';
    }
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlatformAdminController controller =
        Provider.of<PlatformAdminController>(context);
    final bool busy = controller.changingSetting == widget.setting.setting;
    final bool mayChange = controller.canChangeMarketSettings;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PlatformAdminPanel(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(PlatformServerWords.setting(context, widget.setting.setting),
                style: robotoMedium.copyWith(
                    fontSize: 15)),
            Text(
              PlatformServerWords.settingMeans(context, widget.setting.setting, widget.setting.means),
              style: robotoRegular.copyWith(
                  fontSize: 13.5,
                  color: Theme.of(context).hintColor),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(
              _state(context),
              style: robotoRegular.copyWith(
                  fontSize: 13.5,
                  color: Theme.of(context).hintColor),
            ),
            if (mayChange) ...<Widget>[
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              TextField(
                controller: _value,
                maxLength: widget.setting.limit,
                maxLines: widget.setting.limit > 200 ? 3 : 1,
                decoration: const InputDecoration(),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[
                if (busy)
                  const Padding(
                    padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                else ...<Widget>[
                  TextButton(
                    onPressed: () => _change(controller, null),
                    child: Text(getTranslated(
                        'platform_admin_clear_setting', context)!),
                  ),
                  TextButton(
                    style: platformActionStyle(context),
                    onPressed: () => _change(
                        controller,
                        _value.text.trim().isEmpty
                            ? null
                            : _value.text.trim()),
                    child: Text(
                        getTranslated('platform_admin_save_setting', context)!),
                  ),
                ],
              ]),
            ],
          ])),
    );
  }

  Future<void> _change(PlatformAdminController controller, String? value) =>
      withAFreshProof(
          context,
          controller,
          () => controller.changeMarketSetting(
              setting: widget.setting.setting, value: value));

  /// "Nobody has set this", "Cleared by #4 · …" or "Set by #4 · …" -- three states and
  /// not two, because a setting nobody has touched and one an operator CLEARED are
  /// different facts (L2-5).
  String _state(BuildContext context) {
    if (!widget.setting.set) {
      return getTranslated('platform_admin_setting_never_set', context)!;
    }

    final String who = '#${widget.setting.changedBy ?? 0}'
        '${widget.setting.changedAt == null ? '' : ' · ${PlatformAdminTexts.moment(widget.setting.changedAt!)}'}';

    return widget.setting.cleared
        ? '${getTranslated('platform_admin_setting_cleared', context)!} $who'
        : '${getTranslated('platform_admin_setting_changed', context)!} $who';
  }
}
