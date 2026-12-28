import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Money still to change hands after an order was edited, and what can be done about it.
class AmountDueCard extends StatelessWidget {
  final String price;
  final String title;
  final String description;
  final String? buttonText;
  final Function? onTap;
  final bool? showButton;

  const AmountDueCard({
    super.key,
    required this.price,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onTap,
    this.showButton = false,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNoticeWidget(
      icon: Icons.account_balance_wallet_outlined,
      color: palette.warning,
      title: title,
      action: showButton ?? false
          ? FilledButton(
              onPressed: () => onTap?.call(),
              child: Text(buttonText ?? ''),
            )
          : null,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(price,
                style:
                    robotoBold.copyWith(fontSize: 24, color: palette.text)),
            Text(description),
          ]),
    );
  }
}
