import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_rate_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_roll_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the tax of an order came about, as its receipt: each part of it and what they add up to, and the
/// stamp that says whether the order is paid.
class TaxDetailBottomSheetWidget extends StatelessWidget {
  final OrderTransactions? orderModel;
  const TaxDetailBottomSheetWidget({super.key, required this.orderModel});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String paid = orderModel?.order?.paymentStatus ?? 'unpaid';

    return LavkooSheetWidget(
      title: '${getTranslated('order_no', context)} ${lavkooApart('#${orderModel?.orderId}')}',
      child: LavkooReceiptWidget(
        margin: const EdgeInsets.only(bottom: 12),
        head: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(TaxRollWidget.howCharged(context, orderModel),
                  style: LavkooType.title.copyWith(color: palette.text)),
              Text(DayNames.day(context, orderModel?.createdAt),
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ]),
        lines: <Widget>[
          if (orderModel?.order != null)
            LavkooFactWidget(
              name: getTranslated('order_amount', context)!,
              value: PriceConverter.convertPrice(
                  context, orderModel?.order?.orderAmount),
            ),
          for (final AllVatGroups group
              in orderModel?.vatAmountFormats?.allVatGroups ??
                  <AllVatGroups>[]) ...<Widget>[
            const LavkooDottedLineWidget(),
            Text(TaxRateWidget.nameOfTheTax(context, group.groupName),
                style: LavkooType.label.copyWith(color: palette.text)),
            for (final TaxItem part in group.data ?? <TaxItem>[])
              LavkooFactWidget(
                  name: part.name,
                  value: PriceConverter.convertPrice(context, part.taxAmount)),
          ],
        ],
        total: LavkooFactWidget(
          name: getTranslated('total_vat_amount', context)!,
          value: PriceConverter.convertPrice(context, orderModel?.tax),
          isStrong: true,
        ),
        foot: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: LavkooStampWidget(
            words: getTranslated(paid, context)!,
            icon: paid == 'paid'
                ? Icons.check_rounded
                : Icons.hourglass_empty_rounded,
            color: paid == 'paid' ? palette.success : palette.warning,
            size: 84,

          ),
        ),
      ),
    );
  }
}
