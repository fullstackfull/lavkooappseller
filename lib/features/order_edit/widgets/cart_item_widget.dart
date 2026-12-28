import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stepper_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_cart_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A line on the slip of an order that is being corrected. What it held before stays readable beside what it shall hold,
/// and a line that was taken out stays in its place, crossed out, until the order is saved.
class ItemCartWidget extends StatelessWidget {
  const ItemCartWidget({super.key, required this.line, required this.isOnlyOne});

  final OrderEditCartModel line;

  /// The last thing the order holds: an order without goods is no order.
  final bool isOnlyOne;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooGrowWidget(
      child: Stack(children: <Widget>[
        if (line.isChanged)
          PositionedDirectional(
            start: 0,
            top: 18,
            bottom: 18,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                  color: line.isTakenOut
                      ? palette.errorMark
                      : line.isOrderProduct
                          ? palette.warning
                          : palette.successMark,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 14),
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _dimmed(LavkooPhotoWidget.arched(
                    url: line.product?.thumbnailFullUrl?.path ?? '',
                    size: 64)),
                const SizedBox(width: 14),
                Expanded(
                  child: line.isTakenOut ? _takenOut(context) : _kept(context),
                ),
              ]),
        ),
      ]),
    );
  }

  Widget _dimmed(Widget child) => Opacity(
      opacity: line.isTakenOut || !line.mayBeChanged ? .45 : 1, child: child);

  Widget _takenOut(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LavkooNameText(lavkooProductName(line.product?.name),
            maxLines: 1,
            style: LavkooType.label.copyWith(
                color: palette.mutedText,
                decoration: TextDecoration.lineThrough)),
        Row(children: <Widget>[
          Expanded(
            child: Text(getTranslated('taken_out', context)!,
                style: LavkooType.small.copyWith(color: palette.error)),
          ),
          TextButton.icon(
            onPressed: () => context.read<OrderEditController>().putBack(line),
            icon: const Icon(Icons.undo_rounded, size: 19),
            label: Text(getTranslated('put_back', context)!),
          ),
        ]),
      ],
    );
  }

  Widget _kept(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final OrderEditController order = context.read<OrderEditController>();
    final String? note = _note(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LavkooProductNameWidget(name: line.product?.name),
                if (line.variant?.trim().isNotEmpty ?? false)
                  LavkooNameText(ServedWords.ofKind(line.variant!, context),
                      maxLines: 1,
                      style:
                          LavkooType.note.copyWith(color: palette.mutedText)),
              ],
            ),
          ),
          if (line.mayBeChanged && !isOnlyOne)
            LavkooIconButtonWidget(
              icon: Icons.close_rounded,
              label: getTranslated('take_out_of_the_order', context)!,
              onTap: () => order.removeFormCart(line),
            )
          else
            const SizedBox(width: 8),
        ]),
        const SizedBox(height: 8),
        Row(children: <Widget>[
          Expanded(child: _price(context)),
          const SizedBox(width: 10),
          if (line.mayBeChanged)
            LavkooStepperWidget(
              quantity: line.quantity,
              least: line.least,
              most: line.most,
              size: 44,
              onChanged: (int quantity) => order.setQuantity(line, quantity),
            )
          else
            LavkooFigureText('× ${line.quantity}',
                size: 20, color: palette.mutedText),
          const SizedBox(width: 8),
        ]),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(note,
                style: LavkooType.small.copyWith(
                    color: line.isOrderProduct
                        ? palette.warning
                        : palette.success)),
          ),
      ],
    );
  }

  Widget _price(BuildContext context) {
    final Product? product = line.product;
    if (product == null) return const SizedBox.shrink();
    final ProductPrice price =
        ProductPrice.of(context, product, unitPrice: line.price);

    return LavkooPriceWidget(now: price.now, before: price.before);
  }

  /// The one thing there is to say about this line.
  String? _note(BuildContext context) {
    String word(String key) => getTranslated(key, context)!;
    if (!line.mayBeChanged) return word('digital_product_not_allowed');
    if (isOnlyOne && line.quantity == line.least) {
      return word('cannot_delete_all_product');
    }
    if (line.quantity == line.most && line.quantity > line.had) {
      return word('that_is_all_in_stock');
    }
    if (line.quantity == line.least && line.least > 1) {
      return '${word('minimum_order_quantity_is')} ${line.least}';
    }
    if (!line.isOrderProduct) return word('added_now');

    return line.isChanged ? '${word('it_was')}: ${line.had}' : null;
  }
}
