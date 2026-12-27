import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/order_list_card_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_info_card.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// How the tax of an order came about: each part of it, and what they add up to.
class TaxDetailBottomSheetWidget extends StatelessWidget {
  final OrderTransactions? orderModel;
  const TaxDetailBottomSheetWidget({super.key, required this.orderModel});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String paid = orderModel?.order?.paymentStatus ?? 'unpaid';

    return LavkooSheetWidget(
      title: '${getTranslated('order_id', context)} #${orderModel?.orderId}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${DayNames.day(context, orderModel?.createdAt)} · ${OrderListCardWidget.howCharged(context, orderModel)}',
            style: robotoRegular.copyWith(fontSize: 13.5, color: palette.mutedText)),
        const SizedBox(height: 14),
        if (orderModel?.order != null)
          LavkooFactWidget(
          name: getTranslated('payment', context)!,
          value: PriceConverter.convertPrice(context, orderModel?.order?.orderAmount),
        ),
        LavkooFactWidget(
          name: getTranslated('payment_status', context)!,
          valueWidget: LavkooPillWidget(
            text: getTranslated(paid, context)!,
            color: paid == 'paid' ? palette.success : palette.warning,
          ),
        ),
        for (final AllVatGroups group in orderModel?.vatAmountFormats?.allVatGroups ?? <AllVatGroups>[]) ...[
          const Divider(height: 24),
          Text(TaxInfoCard.nameOfTheTax(context, group.groupName), style: robotoBold.copyWith(fontSize: 14.5, color: palette.text)),
          const SizedBox(height: 4),
          for (final TaxItem part in group.data ?? <TaxItem>[])
            LavkooFactWidget(name: part.name, value: PriceConverter.convertPrice(context, part.taxAmount)),
        ],
        const Divider(height: 24),
        LavkooFactWidget(
          name: getTranslated('total_vat_amount', context)!,
          value: PriceConverter.convertPrice(context, orderModel?.tax),
          isStrong: true,
        ),
      ]),
    );
  }
}
