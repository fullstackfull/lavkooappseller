import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class HoldOrderProductListPopup extends StatelessWidget {
  final List<CartModel>? cart;
  const HoldOrderProductListPopup({super.key, this.cart});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final CartController cartController = Provider.of<CartController>(context, listen: false);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, color: palette.mutedText);

    return LavkooSheetWidget(
      title: '${getTranslated('product_list', context)}',
      child: Column(children: [
        for (final (int index, CartModel line) in cart!.indexed) ...[
          if (index > 0) Divider(height: 1, color: palette.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomImageWidget(image: '${line.product?.thumbnailFullUrl?.path}', width: 52, height: 52, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(line.product?.name ?? '',
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 14, color: palette.text),
                ),
                if (_kindOf(line).isNotEmpty) Text(_kindOf(line), style: quiet),
                Text('${line.quantity} × ${ServedWords.ofUnit(line.product!.unit ?? '', context)}', style: quiet),
              ])),
              const SizedBox(width: 8),
              Text(PriceConverter.convertPrice(context, cartController.calculateProductPrice(line)),
                style: robotoBold.copyWith(fontSize: 14, color: palette.text),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  String _kindOf(CartModel line) =>
      line.variant != null && line.variant != '' ? line.variant! : line.varientKey ?? '';
}
