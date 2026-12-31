import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/category_wise_shipping_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What is being written about the delivery from one department, until it is saved.
class DeliveryOfADepartment {
  DeliveryOfADepartment(this.department, {required this.asKept})
      : cost = TextEditingController(text: asKept),
        isPerPiece = department.multiplyQty ?? false;

  final AllCategoryShippingCost department;

  /// The price the server keeps, as it is typed.
  final String asKept;
  final TextEditingController cost;
  final FocusNode node = FocusNode();

  /// Whether each piece is charged for, or the department once.
  bool isPerPiece;

  double? get amount => double.tryParse(cost.text.trim());

  bool get isChanged =>
      amount != double.tryParse(asKept) ||
      isPerPiece != (department.multiplyQty ?? false);

  void dispose() {
    cost.dispose();
    node.dispose();
  }
}

/// A department on its shelf, and the tag that hangs from the board with what its delivery costs.
class ShelfOfADepartmentWidget extends StatelessWidget {
  const ShelfOfADepartmentWidget({
    super.key,
    required this.delivery,
    required this.onChanged,
    this.fault,
  });

  final DeliveryOfADepartment delivery;
  final VoidCallback onChanged;

  /// Why what stands on the tag cannot be a price.
  final String? fault;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Category? department = delivery.department.category;

    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            const SizedBox(width: 12),
            LavkooPhotoWidget.arched(
                url: department?.iconFullUrl?.path ?? '', size: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(department?.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.title.copyWith(color: palette.text)),
              ),
            ),
          ],
        ),
        Container(
          height: 5,
          decoration: BoxDecoration(
            color: palette.accent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: <Widget>[
              Expanded(child: _rule(context, palette)),
              _tag(context, palette),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _rule(BuildContext context, LavkooPalette palette) {
    final String price = AmountInWords.typed(delivery.cost.text.trim(),
        mark: PriceConverter.currencyMark(context),
        language: AmountInWords.languageOf(context));

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: <Widget>[
          LavkooSegmentsWidget<bool>(
            height: 44,
            segments: <bool, String>{
              false: getTranslated('charged_once', context)!,
              true: getTranslated('multiply_with_qty', context)!,
            },
            chosen: delivery.isPerPiece,
            onChosen: (bool isPerPiece) {
              delivery.isPerPiece = isPerPiece;
              onChanged();
            },
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Text(
              fault ??
                  (delivery.isPerPiece && delivery.amount != null
                      ? '${getTranslated('for_two_pieces', context)} ${lavkooApart('2 × $price')}'
                      : getTranslated(
                          delivery.isPerPiece
                              ? 'every_piece_is_charged_for'
                              : 'however_many_pieces',
                          context)!),
              style: LavkooType.note.copyWith(
                  height: 1.45,
                  color: fault == null ? palette.secondText : palette.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(BuildContext context, LavkooPalette palette) => CustomPaint(
        painter: _Tag(
          card: palette.surface,
          edge: fault == null ? palette.accent : palette.errorMark,
          cord: palette.accent,
        ),
        child: SizedBox(
          width: 116,
          height: _Tag.drop + 74,
          child: Padding(
            padding: const EdgeInsets.only(top: _Tag.drop + 14, bottom: 6),
            child: Column(children: <Widget>[
              Expanded(
                child: Semantics(
                  label: getTranslated('cost_per_product', context),
                  child: TextField(
                    controller: delivery.cost,
                    focusNode: delivery.node,
                    onChanged: (_) => onChanged(),
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.next,
                    // The name on the board stays in sight above the tag.
                    scrollPadding: const EdgeInsets.fromLTRB(20, 130, 20, 40),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: MarketMoney.inputFormatters(
                        outsideMarket: [
                          MoneyInputFormatter(
                              decimals: PriceConverter.decimalsToType(context))
                        ]),
                    style:
                        LavkooType.figure(23, weight: 350, color: palette.text),
                    decoration: const InputDecoration(
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ),
              ),
              Text(PriceConverter.currencyMark(context),
                  style: LavkooType.axis.copyWith(color: palette.secondText)),
            ]),
          ),
        ),
      );
}

/// The card of the tag with its hole, and the string it hangs by from the board above.
class _Tag extends CustomPainter {
  const _Tag({required this.card, required this.edge, required this.cord});

  final Color card;
  final Color edge;
  final Color cord;

  /// How far below the board the card hangs.
  static const double drop = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    final Offset hole = Offset(middle, drop + 9);
    final Path shape = Path()
      ..moveTo(18, drop)
      ..lineTo(size.width - 18, drop)
      ..lineTo(size.width, drop + 18)
      ..lineTo(size.width, size.height - 12)
      ..quadraticBezierTo(size.width, size.height, size.width - 12, size.height)
      ..lineTo(12, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - 12)
      ..lineTo(0, drop + 18)
      ..close();

    canvas
      ..drawPath(
          Path.combine(PathOperation.difference, shape,
              Path()..addOval(Rect.fromCircle(center: hole, radius: 3.6))),
          Paint()..color = card)
      ..drawPath(shape, _line(edge, 1.4))
      ..drawCircle(hole, 3.6, _line(edge, 1.2))
      ..drawLine(Offset(middle - 9, 0), hole, _line(cord, 1.2))
      ..drawLine(Offset(middle + 9, 0), hole, _line(cord, 1.2));
  }

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_Tag old) =>
      old.card != card || old.edge != edge || old.cord != cord;
}
