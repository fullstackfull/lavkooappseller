import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_asset_image_widget.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One step of an order's way, how many orders stand on it, and the way to them. [color] is its part of
/// the bar under the steps.
class OrderTypeButtonHeadWidget extends StatelessWidget {
  final String? text;
  final Color color;
  final int index;
  final Function? callback;
  final int numberOfOrder;
  final String image;

  const OrderTypeButtonHeadWidget({
    super.key,
    required this.text,
    required this.color,
    required this.index,
    required this.callback,
    required this.numberOfOrder,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Expanded(
      child: MergeSemantics(
        child: InkWell(
          onTap: () {
            context.read<OrderController>().setIndex(context, index);
            callback?.call();
          },
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(children: <Widget>[
              CustomAssetImageWidget(image,
                  height: 22, width: 22, color: palette.primary),
              const SizedBox(height: 6),
              Text('$numberOfOrder',
 semanticsLabel: '$numberOfOrder ${getTranslated('orders', context)}',
                  style: robotoBold.copyWith(
                      fontSize: 26,
                      height: 1.2,
                      color: numberOfOrder == 0
                          ? palette.mutedText
                          : palette.text)),
              const SizedBox(height: 2),
              Text(text ?? '',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      height: 1.3,
                      color: palette.mutedText)),
              const Spacer(),
              const SizedBox(height: 6),
              Container(
                  width: 8,
                  height: 8,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle)),
            ]),
          ),
        ),
      ),
    );
  }
}
