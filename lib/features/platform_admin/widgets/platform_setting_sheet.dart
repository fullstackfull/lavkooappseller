import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Writes a plate anew, or wipes it. It stays open while the server has not agreed, and says what the server refused.
class PlatformSettingSheet extends StatefulWidget {
  const PlatformSettingSheet._(
      {required this.controller, required this.setting});

  final PlatformAdminController controller;
  final PlatformMarketSettingModel setting;

  static Future<void> show(
      BuildContext context, PlatformMarketSettingModel setting) {
    final PlatformAdminController controller =
        context.read<PlatformAdminController>();

    return showLavkooSheet<void>(
        context,
        (_) =>
            PlatformSettingSheet._(controller: controller, setting: setting));
  }

  @override
  State<PlatformSettingSheet> createState() => _PlatformSettingSheetState();
}

class _PlatformSettingSheetState extends State<PlatformSettingSheet> {
  late final TextEditingController _value =
      TextEditingController(text: widget.setting.value ?? '');
  PlatformAdminFailure? _refusal;

  /// Longer than this a setting is written over several lines.
  static const int _oneLine = 200;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  String get _name =>
      PlatformServerWords.setting(context, widget.setting.setting);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, _) {
          final bool isBusy =
              widget.controller.changingSetting == widget.setting.setting;

          return LavkooSheetWidget(
            title: _name,
            above: _refusal == null
                ? null
                : PlatformAdminFailureBanner(failure: _refusal!),
            actions: <Widget>[
              LavkooBusyButtonWidget(
                text: getTranslated('platform_admin_save_setting', context)!,
                isBusy: isBusy,
                onPressed: () => _change(
                    _value.text.trim().isEmpty ? null : _value.text.trim()),
              ),
            ],
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PlatformTextField(
                    name: _name,
                    note: PlatformServerWords.settingMeans(
                        context, widget.setting.setting, widget.setting.means),
                    controller: _value,
                    most: widget.setting.limit,
                    lines: widget.setting.limit > _oneLine ? 3 : 1,
                  ),
                  if (!widget.setting.cleared)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LavkooGraveButtonWidget(
                        icon: Icons.delete_outline_rounded,
                        text: getTranslated(
                            'platform_admin_clear_setting', context)!,
                        onPressed: isBusy ? null : _clear,
                      ),
                    ),
                ]),
          );
        },
      );

  Future<void> _clear() async {
    final bool isAgreed = await askThePlatformOperator(context,
        title: getTranslated('platform_admin_clear_setting', context)!,
        question:
            '$_name\n${getTranslated('platform_admin_clear_setting_question', context)!}',
        isGrave: true);

    if (isAgreed && mounted) await _change(null);
  }

  Future<void> _change(String? value) async {
    FocusScope.of(context).unfocus();
    setState(() => _refusal = null);
    final PlatformAdminFailure? refusal = await withAFreshProof(
        context,
        widget.controller,
        () => widget.controller
            .changeMarketSetting(setting: widget.setting.setting, value: value),
        title: _name);

    if (!mounted) return;
    if (refusal != null) return setState(() => _refusal = refusal);

    LavkooHaptics.success();
    Navigator.of(context).pop();
  }
}
