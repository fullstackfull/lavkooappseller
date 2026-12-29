import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The products of the shop on their shelf, to choose the one whose reviews are wanted.
class ReviewProductFilterWidget extends StatefulWidget {
  const ReviewProductFilterWidget({super.key});

  @override
  State<ReviewProductFilterWidget> createState() =>
      _ReviewProductFilterWidgetState();
}

class _ReviewProductFilterWidgetState extends State<ReviewProductFilterWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _read(ProductController products, int? offset) =>
      products.getSellerProductList(
          context.read<ProfileController>().userInfoModel!.id.toString(),
          offset!,
          LocalizationController.apiLanguageCode(context),
          '',
          filterSearchModel: FilterModel(reload: false));

  @override
  Widget build(BuildContext context) {
    final ProductReviewController reviews =
        context.read<ProductReviewController>();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .75,
      child: Column(children: <Widget>[
        LavkooSheetHeadWidget(title: getTranslated('select_product', context)!),
        Expanded(
          child: Consumer<ProductController>(
            builder: (BuildContext context, ProductController products, _) =>
                SingleChildScrollView(
              controller: _scrollController,
              child: PaginatedListViewWidget(
                scrollController: _scrollController,
                onPaginate: (int? offset) => _read(products, offset),
                totalSize: products.sellerProductModel?.totalSize,
                offset: products.sellerProductModel?.offset,
                itemView: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints room) {
                      final int beside = room.maxWidth < 330 ? 2 : 3;
                      final double wide =
                          (room.maxWidth - 12 * (beside - 1)) / beside;

                      return Wrap(
                          spacing: 12,
                          runSpacing: 18,
                          children: <Widget>[
                            for (final (int index, Product product)
                                in (products.sellerProductModel?.products ??
                                        const <Product>[])
                                    .indexed)
                              _OnTheShelf(
                                product: product,
                                wide: wide,
                                isChosen:
                                    product.id == reviews.selectedProductId,
                                onTap: () => reviews.setReviewProductIndex(
                                    index, product.id, product.name, true),
                              ),
                          ]);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// One of two or three beside each other, its whole name under the photograph.
class _OnTheShelf extends StatelessWidget {
  const _OnTheShelf({
    required this.product,
    required this.wide,
    required this.isChosen,
    required this.onTap,
  });

  final Product product;
  final double wide;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      selected: isChosen,
      child: LavkooPressWidget(
        onTap: onTap,
        child: SizedBox(
          width: wide,
          child: Column(children: <Widget>[
            LavkooNicheWidget(
              width: wide,
              height: wide * 1.12,
              isChosen: isChosen,
              child: LavkooPhotoWidget(
                url: '${product.thumbnailFullUrl?.path}',
                width: wide,
                height: wide * 1.12,
                corners: BorderRadius.zero,
              ),
            ),
            const SizedBox(height: 8),
            Text(product.name ?? '',
                maxLines: 4,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.note.copyWith(
                    fontSize: 13,
                    height: 1.4,
                    color: isChosen ? palette.text : palette.secondText)),
          ]),
        ),
      ),
    );
  }
}
