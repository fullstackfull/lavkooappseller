import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A line of an invoice: its number, what was sold, how many of it and for how much.
class InvoiceElementViewWidget extends StatelessWidget {
  final bool isBold;
  final String? title;
  final String? serial;
  final String? quantity;
  final String? price;
  const InvoiceElementViewWidget({
    super.key,
    this.serial,
    this.isBold = false,
    this.title,
    this.quantity,
    this.price,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle style = isBold
        ? robotoMedium.copyWith(fontSize: 14, height: 1.5, color: palette.text)
        : robotoRegular.copyWith(fontSize: 13, color: palette.mutedText);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 26, child: Text(serial ?? '', style: style.copyWith(color: palette.mutedText))),
        Expanded(child: Text(title ?? '', style: style)),
        const SizedBox(width: 8),
        SizedBox(width: 40, child: Text(quantity ?? '', textAlign: TextAlign.center, style: style)),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 76),
          child: Text(price ?? '', textAlign: TextAlign.end, style: style),
        ),
      ]),
    );
  }
}
