import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_product_list_item_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What was ordered, as it is taken from the shelf: a photograph, the name, how many. A long list shows its
/// first goods and unfolds the others.
class OrderGoodsWidget extends StatefulWidget {
  const OrderGoodsWidget({super.key, required this.lines});

  final List<OrderDetailsModel> lines;

  static const int shownAtFirst = 5;

  @override
  State<OrderGoodsWidget> createState() => _OrderGoodsWidgetState();
}

class _OrderGoodsWidgetState extends State<OrderGoodsWidget> {
  bool _isWhole = false;

  bool get _isLong => widget.lines.length > OrderGoodsWidget.shownAtFirst + 1;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int pieces = widget.lines
        .fold(0, (int sum, OrderDetailsModel line) => sum + (line.qty ?? 0));
    final int shown = _isLong && !_isWhole
        ? OrderGoodsWidget.shownAtFirst
        : widget.lines.length;

    return LavkooGroupWidget(
      title: getTranslated('product_list', context)!,
      trailing: Text(Counted.pieces.inWords(context, pieces),
          style: LavkooType.note.copyWith(color: palette.mutedText)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooGrowWidget(
            child: Column(children: <Widget>[
              for (int index = 0; index < shown; index++)
                Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 2 : 18),
                  child: OrderedProductListItemWidget(
                      orderDetailsModel: widget.lines[index], index: index),
                ),
            ]),
          ),
          if (_isLong)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: OutlinedButton.icon(
                onPressed: () {
                  LavkooHaptics.selection();
                  setState(() => _isWhole = !_isWhole);
                },
                icon: AnimatedRotation(
                  turns: _isWhole ? .5 : 0,
                  duration: LavkooMotion.of(context).duration,
                  curve: LavkooMotion.curve,
                  child: const Icon(Icons.keyboard_arrow_down_rounded),
                ),
                label: Text(_isWhole
                    ? getTranslated('show_less', context)!
                    : '${getTranslated('show_the_rest_of_the_goods', context)} '
                        '(${widget.lines.length - shown})'),
              ),
            ),
        ],
      ),
    );
  }
}
