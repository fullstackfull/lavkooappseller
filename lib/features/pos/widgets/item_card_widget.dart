import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';

class ItemCartWidget extends StatefulWidget {
  final CartModel? cartModel;
  final int? index;
  final void Function() onChanged;
  const ItemCartWidget({super.key, this.cartModel, this.index, required this.onChanged});

  @override
  State<ItemCartWidget> createState() => _ItemCartWidgetState();
}

class _ItemCartWidgetState extends State<ItemCartWidget> {
  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);

  @override
  Widget build(BuildContext context) {
    double? price;
    if (widget.cartModel?.variation != null) {
      price = widget.cartModel?.variation?.price;
    } else if (widget.cartModel?.varientKey != null) {
      price = widget.cartModel?.digitalVariationPrice;
    } else {
      price = widget.cartModel?.price;
    }


    final LavkooPalette palette = LavkooPalette.of(context);

    return Dismissible(
      key: UniqueKey(),
      direction: DismissDirection.endToStart,
      background: Container(
        color: palette.error,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 16),
        child: Icon(Icons.delete_outline_rounded, color: palette.onPrimary),
      ),
      onDismissed: (_) => _remove(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(children: [
          Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomImageWidget(
                image: '${widget.cartModel!.product!.thumbnailFullUrl?.path}',
                placeholder: Images.placeholderImage,
                width: 48, height: 48,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('${widget.cartModel!.product!.name}',
              maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(fontSize: 14, height: 1.35, color: palette.text),
            )),
            IconButton(
              tooltip: getTranslated('delete', context),
              onPressed: _remove,
              icon: Icon(Icons.close_rounded, size: 20, color: palette.mutedText),
            ),
          ]),
          Row(children: [
            Expanded(child: Text(PriceConverter.convertPrice(context, price!),
              style: robotoBold.copyWith(fontSize: 16, color: palette.text),
            )),
            _step(isIncrement: false, icon: Icons.remove_rounded, label: 'decrease'),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44),
              child: Text('${widget.cartModel!.quantity}',
                textAlign: TextAlign.center,
                style: robotoBold.copyWith(fontSize: 17, color: palette.text),
              ),
            ),
            _step(isIncrement: true, icon: Icons.add_rounded, label: 'increase'),
          ]),
        ]),
      ),
    );
  }

  Widget _step({required bool isIncrement, required IconData icon, required String label}) {
    return LavkooIconButtonWidget(
      icon: icon,
      label: getTranslated(label, context) ?? '',
      onTap: () {
        final CartController cartController = Provider.of<CartController>(context, listen: false);
        cartController.setQuantity(context, isIncrement, widget.index, showToaster: true);
        widget.onChanged();
        _debounce.run(() => cartController.getTaxAmount());
      },
    );
  }

  void _remove() {
    final CartController cartController = Provider.of<CartController>(context, listen: false);
    cartController.removeFromCart(widget.index!);
    widget.onChanged();
    cartController.getTaxAmount();
  }
}
