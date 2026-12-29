import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_picture_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_rack_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The product as customers will see it, growing with every answer: until it has a picture its niche holds a bottle that
/// fills with every chapter that is done.
class ProductSoFarWidget extends StatelessWidget {
  const ProductSoFarWidget(
      {super.key, required this.draft, required this.onPictures});

  final ProductDraft draft;
  final VoidCallback onPictures;

  static const double _wide = 128;
  static const double _tall = 160;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        buttons: <Widget>[
          LavkooRoundButtonWidget(
            icon: Icons.photo_camera_outlined,
            label: getTranslated('chapter_pictures', context)!,
            look: LavkooRoundLook.dark,
            size: 48,
            onTap: onPictures,
          ),
        ],
        child: Builder(
          builder: (BuildContext context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooStageNameWidget(
                  getTranslated('as_customers_see_it', context)!),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  _niche(context),
                  const SizedBox(width: 18),
                  Expanded(child: _words(context)),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _niche(BuildContext context) {
    final PictureSource? picture = draft.mainPicture;

    return SizedBox(
      width: _wide,
      height: _tall,
      child: AnimatedSwitcher(
        duration: LavkooMotion.of(context).duration,
        child: picture == null
            ? LavkooNicheWidget(
                width: _wide,
                height: _tall,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: LavkooBottleWidget(
                    bottle: LavkooBottle.square,
                    level: _chaptersDone / ProductChapter.values.length,
                    state: LavkooLevel.plenty,
                    height: 112,
                  ),
                ),
              )
            : ProductPictureWidget(
                picture,
                key: ValueKey<PictureSource>(picture),
                width: _wide,
                height: _tall,
                corners: const BorderRadius.vertical(
                    top: Radius.circular(_wide / 2),
                    bottom: Radius.circular(18)),
              ),
      ),
    );
  }

  int get _chaptersDone => ProductChapter.values.where(draft.isDone).length;

  Widget _words(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = draft.nameFor(context);

    return LavkooGrowWidget(
      alignment: Alignment.bottomCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (name.isEmpty)
            Text(getTranslated('its_name_will_stand_here', context)!,
                style: LavkooType.title.copyWith(color: palette.mutedText))
          else
            LavkooProductNameWidget(
                name: name,
                brand: draft.brandName,
                maxLines: 4,
                style: LavkooType.title.copyWith(color: palette.text)),
          if (draft.price > 0) ...<Widget>[
            const SizedBox(height: 10),
            _price(context),
          ],
          if (draft.shades.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: <Widget>[
              for (final ProductColors shade in draft.shades)
                ShadeDotWidget(shade: shade, size: 20),
            ]),
          ],
        ],
      ),
    );
  }

  Widget _price(BuildContext context) {
    final ProductPrice price = ProductPrice.of(
        context,
        Product(
          unitPrice: draft.price,
          discount: ProductDraft.numberOf(draft.form.discountController),
          discountType: draft.form.discountType,
        )..money = draft.original?.money);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: LavkooPriceWidget(
          now: price.now, before: price.before, off: price.off, size: 28),
    );
  }
}
