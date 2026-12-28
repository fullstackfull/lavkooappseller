import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/barcode_scan_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/till_sum.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_customer_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_vouchers_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/item_card_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

typedef _TakenOff = ({int place, CartModel line});

/// The bill of the sale in hand, on a strip of paper that stands in the slot of the till until it is paid.
class BillPaperWidget extends StatefulWidget {
  const BillPaperWidget(
      {super.key, required this.minHeight, required this.onEmptied});

  /// The paper reaches down to its slot however little is written on it.
  final double minHeight;
  final VoidCallback onEmptied;

  @override
  State<BillPaperWidget> createState() => _BillPaperWidgetState();
}

class _BillPaperWidgetState extends State<BillPaperWidget> {
  static const EdgeInsets _edges = EdgeInsets.fromLTRB(16, 22, 16, 24);

  CartModel? _open;
  _TakenOff? _takenOff;

  CartController get _till =>
      Provider.of<CartController>(context, listen: false);

  void _touch(CartModel line) =>
      setState(() => _open = identical(_open, line) ? null : line);

  void _takeOff(int place, CartModel line) {
    setState(() => _takenOff = (place: place, line: line));
    _till.removeFromCart(place);
  }

  void _putBack() {
    _till.putBack(_takenOff!.place, _takenOff!.line);
    setState(() => _takenOff = null);
  }

  void _empty() => LavkooAskWidget.show(
        context,
        title: getTranslated('empty_the_bill', context)!,
        note: getTranslated('empty_the_bill_note', context)!,
        action: getTranslated('empty_the_bill', context)!,
        onYes: widget.onEmptied,
      );

  @override
  Widget build(BuildContext context) {
    final CartController till = context.watch<CartController>();

    return LavkooPaneWidget(
      corner: 4,
      outline: const LavkooReceiptBorder(isTornAbove: true),
      padding: _edges,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            minHeight: math.max(0, widget.minHeight - _edges.vertical)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const BillCustomerWidget(),
            const LavkooDottedLineWidget(height: 29),
            if (till.lines.isEmpty && _takenOff == null)
              _blank()
            else ...<Widget>[
              _goods(till),
              if (till.lines.isNotEmpty) ..._underTheGoods(till),
            ],
          ],
        ),
      ),
    );
  }

  Widget _blank() => LavkooEmptyWidget(
        scene: LavkooScene.bagEmpty,
        padding: const EdgeInsets.fromLTRB(8, 20, 8, 20),
        title: getTranslated('no_item_in_your_cart', context)!,
        note: getTranslated('touch_or_scan_a_product', context),
        action: Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () =>
                  Provider.of<BarcodeScanController>(context, listen: false)
                      .scanProductBarCode(context),
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
              label: Text(getTranslated('scan_a_barcode', context)!),
            ),
            OutlinedButton(
              onPressed: () => Navigator.maybePop(context),
              child: Text(getTranslated('back_to_the_products', context)!),
            ),
          ],
        ),
      );

  Widget _goods(CartController till) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final CartModel? open = till.lines.length == 1 ? till.lines.first : _open;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (till.lines.isNotEmpty)
          Semantics(
            header: true,
            child: Text(Counted.pieces.inWords(context, till.pieces),
                style: LavkooType.label.copyWith(color: palette.text)),
          ),
        if (till.lines.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 4),
            child: Text(getTranslated('touch_a_line_to_change_it', context)!,
                style: LavkooType.note.copyWith(color: palette.mutedText)),
          ),
        for (int place = 0; place <= till.lines.length; place++) ...<Widget>[
          if (_takenOff?.place == place) _slip(palette, _takenOff!.line),
          if (place < till.lines.length)
            ItemCartWidget(
              key: ObjectKey(till.lines[place]),
              line: till.lines[place],
              isOpen: identical(open, till.lines[place]),
              onTap: () => _touch(till.lines[place]),
              onRemoved: () => _takeOff(place, till.lines[place]),
            ),
        ],
      ],
    );
  }

  /// In the place of a line that was taken off, until something else is changed.
  Widget _slip(LavkooPalette palette, CartModel line) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: palette.fill,
              borderRadius: BorderRadius.circular(LavkooShape.inner)),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
            child: Row(children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(getTranslated('taken_off_the_bill', context)!,
                        style: LavkooType.small
                            .copyWith(color: palette.mutedText)),
                    LavkooProductNameWidget(
                        name: line.product?.name, maxLines: 1),
                  ],
                ),
              ),
              TextButton(
                  onPressed: _putBack,
                  child: Text(getTranslated('undo', context)!)),
            ]),
          ),
        ),
      );

  List<Widget> _underTheGoods(CartController till) {
    final TillSum sum = TillSum.of(context, till);
    String written(double amount) =>
        PriceConverter.convertPrice(context, amount);

    return <Widget>[
      const LavkooDottedLineWidget(height: 29),
      BillVouchersWidget(sum: sum),
      const SizedBox(height: 14),
      LavkooFactWidget(
          name: getTranslated('subtotal', context)!, value: written(sum.goods)),
      if (sum.productDiscount > 0)
        LavkooFactWidget(
            name: getTranslated('product_discount', context)!,
            value: '-${written(sum.productDiscount)}'),
      if (sum.coupon > 0)
        LavkooFactWidget(
            name: getTranslated('coupon_discount', context)!,
            value: '-${written(sum.coupon)}'),
      if (sum.extraDiscount > 0)
        LavkooFactWidget(
            name: getTranslated('extra_discount', context)!,
            value: '-${written(sum.extraDiscount)}'),
      _Tax(till: till, tax: written(sum.tax)),
      const SizedBox(height: 22),
      LavkooGraveButtonWidget(
          text: getTranslated('empty_the_bill', context)!,
          icon: Icons.delete_outline_rounded,
          onPressed: _empty),
    ];
  }
}

/// The server works the tax out. The line says when it is asked, and when it did not answer.
class _Tax extends StatelessWidget {
  const _Tax({required this.till, required this.tax});

  final CartController till;
  final String tax;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isUnread = till.whyNotRead(CartController.tax) != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooFactWidget(
          name: getTranslated('vat', context)!,
          valueWidget: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: <Widget>[
              if (till.isTaxAwaited)
                LavkooBusyMarkWidget(size: 16, color: palette.mutedText),
              if (isUnread)
                TextButton(
                    onPressed: till.getTaxAmount,
                    child: Text(getTranslated('retry', context)!))
              else
                LavkooFigureText(tax,
                    size: 16.5,
                    weight: 500,
                    color:
                        till.isTaxAwaited ? palette.mutedText : palette.text),
            ],
          ),
        ),
        LavkooGrowWidget(
          child: isUnread
              ? Text(getTranslated('tax_not_worked_out', context)!,
                  style: LavkooType.note
                      .copyWith(height: 1.5, color: palette.warning))
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
