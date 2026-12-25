import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
class MyDialogWidget extends StatelessWidget {
  final bool isFailed;
  final double rotateAngle;
  final IconData icon;
  final String? title;
  final String? description;
  const MyDialogWidget({super.key, this.isFailed = false, this.rotateAngle = 0, required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color tone = isFailed ? palette.error : palette.primary;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            height: 72, width: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: tone.withValues(alpha: .09), shape: BoxShape.circle),
            child: Transform.rotate(angle: rotateAngle, child: Icon(icon, size: 32, color: tone)),
          ),
          const SizedBox(height: 16),
          Text(title!, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
          const SizedBox(height: 6),
          Text(description!, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.6, color: palette.mutedText)),
          const SizedBox(height: 20),
          CustomButtonWidget(btnTxt: getTranslated('ok', context), onTap: () => Navigator.pop(context)),
        ]),
      ),
    );
  }
}
