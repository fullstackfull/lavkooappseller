import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The account the shop is paid into, by its facts; what has not been given yet says so.
class BankInfoWidget extends StatelessWidget {
  final String? name;
  final String? bank;
  final String? branch;
  final String? accountNo;

  const BankInfoWidget({super.key, this.name, this.bank, this.branch, this.accountNo});

  @override
  Widget build(BuildContext context) {
    return LavkooRowsWidget(margin: EdgeInsets.zero, children: [
      _fact(context, Icons.person_outline_rounded, 'account_holder', name),
      _fact(context, Icons.account_balance_outlined, 'bank', bank),
      _fact(context, Icons.location_on_outlined, 'branch_name', branch),
      _fact(context, Icons.numbers_rounded, 'account_number', accountNo, isNumber: true),
    ]);
  }

  Widget _fact(BuildContext context, IconData icon, String title, String? value, {bool isNumber = false}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isGiven = value?.trim().isNotEmpty ?? false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(children: [
        Icon(icon, size: 22, color: palette.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated(title, context)!,
                style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
            const SizedBox(height: 2),
            Text(
              isGiven ? value! : getTranslated('not_given_yet', context)!,
              textDirection: isGiven && isNumber ? TextDirection.ltr : null,
              style: isGiven
                  ? robotoBold.copyWith(fontSize: 16, color: palette.text)
                  : robotoRegular.copyWith(fontSize: 14.5, color: palette.mutedText),
            ),
          ]),
        ),
      ]),
    );
  }
}
