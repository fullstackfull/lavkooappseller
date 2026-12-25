import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The way to the steps of setting the shop up, with a ring that closes as they are done. It leaves
/// the app with the last of them.
class SetupGuideButtonWidget extends StatelessWidget {
  const SetupGuideButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Iterable<dynamic> steps =
        context.watch<ShopController>().shopModel?.setupGuideApp?.values ??
            const <dynamic>[];
    final double done = steps.isEmpty
        ? 0
        : steps.where((dynamic step) => step == 1).length / steps.length;

    return Semantics(
      button: true,
      label: getTranslated('setup_start_your_selling', context),
      value: '${(done * 100).round()}%',
      child: Container(
        width: LavkooShape.touch,
        height: LavkooShape.touch,
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Colors.black.withValues(alpha: .12),
                blurRadius: 14,
                offset: const Offset(0, 5)),
          ],
        ),
        child: Stack(alignment: Alignment.center, children: <Widget>[
          SizedBox.expand(
            child: CircularProgressIndicator(
                value: done,
                strokeWidth: 3,
                backgroundColor: palette.border,
                color: palette.primary),
          ),
          Icon(Icons.checklist_rounded, size: 21, color: palette.primary),
        ]),
      ),
    );
  }
}
