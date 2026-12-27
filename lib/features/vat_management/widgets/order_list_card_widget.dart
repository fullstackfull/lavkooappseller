import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_detail_bottom_sheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// An order and the tax on it; pressed, it says how the tax came about.
class OrderListCardWidget extends StatelessWidget {
  final OrderTransactions? orderModel;
  const OrderListCardWidget({super.key, this.orderModel});

  /// How the tax of an order was charged, in the words of the reader.
  static String howCharged(BuildContext context, OrderTransactions? order) => getTranslated(
          order?.order?.taxModel == 'include' ? 'tax_included' : order?.order?.taxType ?? 'order_wise', context) ??
      '';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return InkWell(
      onTap: () => showLavkooSheet<void>(context, (_) => AmountsInWidget(currencyCode: orderModel?.currencyCode, child: TaxDetailBottomSheetWidget(orderModel: orderModel))),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 10, 12),
        child: Row(children: [
          Expanded(
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: Text('${getTranslated('order_no', context)} #${orderModel?.orderId}',
                      style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
                ),
                Text(PriceConverter.convertPrice(context, orderModel?.orderAmount),
                    style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
              ]),
              const SizedBox(height: 2),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Text('${DayNames.day(context, orderModel?.createdAt)} · ${howCharged(context, orderModel)}',
                      style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
                ),
                const SizedBox(width: 10),
                Text(
                    '${getTranslated('vat_all_capital', context)}: ${PriceConverter.convertPrice(context, double.tryParse('${orderModel?.tax}'))}',
                    style: robotoMedium.copyWith(fontSize: 13, height: 1.6, color: palette.primary)),
              ]),
            ]),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, size: 20, color: palette.mutedText),
        ]),
      ),
    );
  }
}
