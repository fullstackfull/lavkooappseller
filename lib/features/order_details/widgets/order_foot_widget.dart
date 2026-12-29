import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/order_step_enum.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_setup_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Over the thumb: the next step of the order, always at the same place, and beside it everything else
/// that can be set about it. A sale of the till has neither.
class OrderFootWidget extends StatelessWidget {
  const OrderFootWidget(
      {super.key, required this.order, required this.isOnlyDigital});

  final Order order;
  final bool isOnlyDigital;

  @override
  Widget build(BuildContext context) {
    if (order.isOfTheTill) return const SizedBox.shrink();
    final OrderStep? step = OrderStep.after(order);
    final String setUp = getTranslated('set_up_the_order', context)!;

    void openSetUp() => OrderSetupBottomSheet.show(context,
        order: order, isOnlyDigital: isOnlyDigital);

    return LavkooBottomBarWidget(children: <Widget>[
      if (step == null)
        OutlinedButton.icon(
          onPressed: openSetUp,
          icon: const Icon(Icons.tune, size: 19),
          label: Text(setUp),
        )
      else
        Row(children: <Widget>[
          LavkooRoundButtonWidget(
              icon: Icons.tune, label: setUp, size: 52, onTap: openSetUp),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () =>
                  OrderStepSheetWidget.show(context, order: order, step: step),
              icon: Icon(step.icon, size: 20),
              label: Text(getTranslated(step.action, context)!),
            ),
          ),
        ]),
    ]);
  }
}
