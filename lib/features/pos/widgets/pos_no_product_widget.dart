import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class PosNoProductWidget extends StatelessWidget {
  const PosNoProductWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 72, horizontal: 24),
      child: Column(children: [
        Icon(Icons.shopping_basket_outlined, size: 44, color: palette.mutedText),
        const SizedBox(height: 16),
        Text(getTranslated('scan_item_or_add_from_item', context) ?? '',
          textAlign: TextAlign.center,
          style: robotoRegular.copyWith(fontSize: 14.5, height: 1.6, color: palette.mutedText),
        ),
      ]),
    );
  }
}
