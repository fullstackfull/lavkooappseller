import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_code_cells.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where a proof is typed: six windows for the code of an authenticator, a line for a recovery code, and under either what was
/// wrong with it. What is typed there belongs to the page that made [field].
class PlatformCodeField extends StatelessWidget {
  const PlatformCodeField(
      {super.key,
      required this.controller,
      required this.focusNode,
      required this.field,
      required this.isRecoveryCode,
      this.fault});

  final TextEditingController controller;
  final FocusNode focusNode;
  final Widget field;
  final bool isRecoveryCode;
  final String? fault;

  @override
  Widget build(BuildContext context) {
    if (isRecoveryCode) {
      return LavkooFieldWidget(
          name: getTranslated('platform_admin_mfa_recovery_hint', context)!,
          fault: fault,
          margin: EdgeInsets.zero,
          child: field);
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PlatformCodeCells(
              controller: controller,
              focusNode: focusNode,
              field: field,
              isWrong: fault != null),
          LavkooGrowWidget(child: _why(context)),
        ]);
  }

  Widget _why(BuildContext context) => fault == null
      ? const SizedBox(width: double.infinity)
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Semantics(
            liveRegion: true,
            child: Text(fault!,
                textAlign: TextAlign.center,
                style: LavkooType.label.copyWith(
                    height: 1.5, color: LavkooPalette.of(context).error)),
          ),
        );
}
