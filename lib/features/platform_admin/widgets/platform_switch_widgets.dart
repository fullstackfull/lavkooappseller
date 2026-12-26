import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Whether something is on, beside its name.
class PlatformOnOffTag extends StatelessWidget {
  final PlatformSwitchable row;

  const PlatformOnOffTag({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminTag(
      label: PlatformAdminTexts.onOrOff(context, isOn: row.isOn),
      color: row.isOn ? palette.success : palette.mutedText,
    );
  }
}

/// Switches an offer, a coupon or a set of products on or off, once the question about it is answered.
class PlatformSwitchButton extends StatelessWidget {
  final PlatformAdminPartController part;
  final PlatformSwitchable row;

  /// What being on, and being off, means for a customer, in words of the reader.
  final String questionOn;
  final String questionOff;
  final Future<bool> Function() onSwitch;

  const PlatformSwitchButton(
      {super.key,
      required this.part,
      required this.row,
      required this.questionOn,
      required this.questionOff,
      required this.onSwitch});

  Future<void> _ask(BuildContext context) => carryOutPlatformAct(
        context,
        part: part,
        title: _text(context),
        question: row.isOn ? questionOff : questionOn,
        changes: <PlatformChange>[
          PlatformChange(
            name: row.title,
            before: PlatformAdminTexts.onOrOff(context, isOn: row.isOn),
            after: PlatformAdminTexts.onOrOff(context, isOn: !row.isOn),
            isFigure: false,
          ),
        ],
        act: onSwitch,
        done: getTranslated('platform_admin_saved', context)!,
      );

  String _text(BuildContext context) => getTranslated(
      row.isOn ? 'platform_admin_switch_off' : 'platform_admin_switch_on',
      context)!;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: platformActionStyle(context),
        onPressed: part.isWriting ? null : () => _ask(context),
        icon: Icon(
            row.isOn ? Icons.toggle_off_outlined : Icons.toggle_on_outlined,
            size: 20),
        label: Text(_text(context)),
      );
}
