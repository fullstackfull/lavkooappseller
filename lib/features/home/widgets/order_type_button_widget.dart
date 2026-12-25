import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One way an order ends: how many did, their share of all that ended, and the way to them.
class OrderTypeButtonWidget extends StatelessWidget {
  final Color color;
  final String? text;
  final int index;
  final int numberOfOrder;
  final double percentage;
  final Function? callback;

  const OrderTypeButtonWidget({
    super.key,
    required this.color,
    this.text,
    required this.index,
    required this.numberOfOrder,
    this.percentage = 0,
    this.callback,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: InkWell(
        onTap: () {
          context.read<OrderController>().setIndex(context, index);
          callback?.call();
        },
        borderRadius: BorderRadius.circular(LavkooShape.inner),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: LavkooShape.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(children: <Widget>[
              Container(
                  width: 10,
                  height: 10,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text ?? '',
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: palette.text)),
              ),
              Text('${(percentage * 100).round()}%',
                  style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: palette.mutedText)),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44),
                child: Text('$numberOfOrder',
 semanticsLabel: '$numberOfOrder ${getTranslated('orders', context)}',
                    textAlign: TextAlign.end,
                    style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: palette.text)),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded,
                  size: 16, color: palette.mutedText),
            ]),
          ),
        ),
      ),
    );
  }
}
