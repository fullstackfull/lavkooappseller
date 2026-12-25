import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_product_list_item_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What was ordered. It opens unfolded and can be folded away.
class ProductListWidget extends StatefulWidget {
  final int orderId;
  const ProductListWidget({super.key, required this.orderId});

  @override
  State<ProductListWidget> createState() => _ProductListWidgetState();
}

class _ProductListWidgetState extends State<ProductListWidget> {
  bool isExpand = true;

  @override
  Widget build(BuildContext context) {
    final Duration duration = LavkooMotion.of(context).duration;

    return Consumer2<OrderController, OrderDetailsController>(
      builder: (BuildContext context, OrderController orderController,
          OrderDetailsController orderDetailsController, _) {
        final int count = orderDetailsController.orderDetails?.length ?? 0;

        return LavkooGroupWidget(
          title: '${getTranslated('product_list', context)} ($count)',
          trailing: IconButton(
            tooltip: isExpand
                ? MaterialLocalizations.of(context).expandedIconTapHint
                : MaterialLocalizations.of(context).collapsedIconTapHint,
            onPressed: () => setState(() => isExpand = !isExpand),
            icon: AnimatedRotation(
              turns: isExpand ? .5 : 0,
              duration: duration,
              curve: LavkooMotion.curve,
              child: Icon(Icons.keyboard_arrow_down_rounded,
                  color: LavkooPalette.of(context).primary),
            ),
          ),
          child: AnimatedSize(
            duration: duration,
            curve: LavkooMotion.curve,
            alignment: Alignment.topCenter,
            child: isExpand
                ? Column(children: <Widget>[
                    for (int index = 0; index < count; index++) ...<Widget>[
                      if (index > 0) const Divider(height: 24),
                      OrderedProductListItemWidget(
                        orderDetailsModel:
                            orderDetailsController.orderDetails![index],
                        paymentStatus: orderController.paymentStatus,
                        orderId: widget.orderId,
                        index: index,
                        length: count,
                      ),
                    ],
                  ])
                : const SizedBox(width: double.infinity),
          ),
        );
      },
    );
  }
}
