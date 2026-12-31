import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/models/wholesale_models.dart';
import 'package:syriacosmeticsmanger/features/wholesale/widgets/amount_of_a_product.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One product and the stairs its price goes down by for the open group: the more pieces, the further in a step stands.
class WholesaleProductWidget extends StatelessWidget {
  const WholesaleProductWidget(
      {super.key, required this.product, this.onTakeAway});

  final WholesaleProduct product;

  /// Null for who may only read the prices.
  final ValueChanged<WholesaleStep>? onTakeAway;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(children: <Widget>[
              LavkooPhotoWidget.arched(url: product.photo, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(lavkooApart(product.name),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              LavkooType.label.copyWith(color: palette.text)),
                      const SizedBox(height: 2),
                      Text(
                          '${getTranslated('everybody_pays', context)} ${amountOfAProduct(context, product, product.publicPrice)}',
                          style: LavkooType.note
                              .copyWith(color: palette.mutedText)),
                    ]),
              ),
            ]),
            const SizedBox(height: 10),
            for (final (int at, WholesaleStep step) in product.steps.indexed)
              _Step(
                  key: ValueKey<int>(step.id),
                  product: product,
                  step: step,
                  depth: _depthOf(at),
                  onTakeAway:
                      onTakeAway == null ? null : () => onTakeAway!(step)),
          ]),
    );
  }

  static const int _deepest = 4;

  int _depthOf(int at) {
    final String variant = product.steps[at].variant;
    return product.steps
        .take(at)
        .where((WholesaleStep one) => one.variant == variant)
        .length
        .clamp(0, _deepest);
  }
}

class _Step extends StatelessWidget {
  const _Step(
      {super.key,
      required this.product,
      required this.step,
      required this.depth,
      this.onTakeAway});

  static const double _tread = 12;

  final WholesaleProduct product;
  final WholesaleStep step;
  final int depth;
  final VoidCallback? onTakeAway;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? odd = step.isBelowCost
        ? 'below_what_it_costs'
        : step.isNoLower
            ? 'everybody_pays_as_little'
            : null;

    return Padding(
      padding: EdgeInsetsDirectional.only(start: depth * _tread, top: 6),
      child: Container(
        constraints: const BoxConstraints(minHeight: LavkooShape.touch),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 4, 6),
        decoration: BoxDecoration(
            color: palette.fill,
            borderRadius: BorderRadius.circular(LavkooShape.inner)),
        child: Row(children: <Widget>[
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (step.variant.isNotEmpty)
                    Text(lavkooApart(step.variant),
                        style: LavkooType.small
                            .copyWith(color: palette.secondText)),
                  Text(
                      getTranslated('from_so_many', context)!.replaceFirst(
                          '%s', Counted.pieces.inWords(context, step.from)),
                      style: LavkooType.note.copyWith(color: palette.text)),
                  if (odd != null)
                    Text(getTranslated(odd, context)!,
                        style:
                            LavkooType.small.copyWith(color: palette.warning)),
                ]),
          ),
          const SizedBox(width: 8),
          LavkooFigureText(amountOfAProduct(context, product, step.price),
              size: 18),
          SizedBox(width: onTakeAway == null ? 10 : 8),
          if (onTakeAway != null)
            LavkooIconButtonWidget(
                icon: Icons.delete_outline_rounded,
                label: getTranslated('take_this_price_away', context)!,
                onTap: onTakeAway!),
        ]),
      ),
    );
  }
}
