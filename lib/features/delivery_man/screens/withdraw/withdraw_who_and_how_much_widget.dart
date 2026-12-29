import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Who asks to be paid, and how much.
class WithdrawWhoAndHowMuchWidget extends StatelessWidget {
  const WithdrawWhoAndHowMuchWidget(
      {super.key,
      required this.name,
      required this.address,
      required this.withdraw,
      this.isQuiet = false});

  /// Empty where the server has him no more.
  final String name;

  /// The picture of him.
  final String? address;
  final Withdraws withdraw;

  /// Whether it was answered already.
  final bool isQuiet;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: <Widget>[
      LavkooFaceWidget(name: name, address: address, size: isQuiet ? 44 : 54),
      const SizedBox(width: 12),
      Expanded(
        child: LavkooFairLineWidget(
          words: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: <Widget>[
              LavkooNameText(
                  name.isEmpty
                      ? '${getTranslated('xid', context)} #${withdraw.id}'
                      : name,
                  maxLines: 2,
                  style: LavkooType.label
                      .copyWith(fontSize: 16, color: palette.text)),
              Text(DayNames.dayAndHour(context, withdraw.createdAt),
                  style: LavkooType.note
                      .copyWith(fontSize: 13, color: palette.mutedText)),
            ],
          ),
          figure: LavkooFigureText(
              RiderMoney.ofRow(context, withdraw.amount, withdraw.currencyCode),
              size: isQuiet ? 18 : 24,
              color: isQuiet ? palette.secondText : palette.text),
        ),
      ),
    ]);
  }
}
