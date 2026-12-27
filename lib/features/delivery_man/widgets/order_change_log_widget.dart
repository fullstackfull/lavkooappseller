import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What happened to an order, one step under the other, by whom and when.
class OrderChangeLogWidget extends StatefulWidget {
  final int? orderId;
  const OrderChangeLogWidget({super.key, this.orderId});

  @override
  State<OrderChangeLogWidget> createState() => _OrderChangeLogWidgetState();
}

class _OrderChangeLogWidgetState extends State<OrderChangeLogWidget> {
  @override
  void initState() {
    super.initState();
    Provider.of<DeliveryManController>(context, listen: false)
        .getDeliveryManOrderHistoryLogList(context, widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: '${getTranslated('history_of_order_no', context)} #${widget.orderId}',
      child: Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
        final steps = deliveryManController.changeLogList;

        if (steps == null) return const LavkooBonesWidget(height: 56, count: 4, padding: EdgeInsets.zero);
        if (steps.isEmpty) {
          return LavkooEmptyWidget(
              scene: LavkooScene.hourglass, title: getTranslated('no_data_found', context) ?? '');
        }

        return Column(children: [
          for (final (int index, step) in steps.indexed)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(children: [
                  Container(
                    width: 12, height: 12, margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
                  ),
                  if (index < steps.length - 1) Expanded(child: Container(width: 2, color: palette.border)),
                ]),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(getTranslated(step.status, context) ?? step.status ?? '',
                          style: robotoMedium.copyWith(fontSize: 15, color: palette.text)),
                      Text(
                        [
                          if (step.userType?.isNotEmpty ?? false) getTranslated(step.userType == 'customer' ? 'the_customer' : step.userType, context) ?? step.userType!,
                          DayNames.dayAndHour(context, step.createdAt),
                        ].join(' · '),
                        style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
        ]);
      }),
    );
  }
}
