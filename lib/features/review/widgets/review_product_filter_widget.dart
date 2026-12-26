import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';

class ReviewProductFilterWidget extends StatefulWidget {
  const ReviewProductFilterWidget({super.key});

  @override
  State<ReviewProductFilterWidget> createState() => _ReviewProductFilterWidgetState();
}

class _ReviewProductFilterWidgetState extends State<ReviewProductFilterWidget> {

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .75,
      child: Column(children: [
        LavkooSheetHeadWidget(title: getTranslated('select_product', context)!),
        Expanded(
          child: Consumer<ProductController>(
            builder: (context, productProvider, _) {
              final products = productProvider.sellerProductModel?.products ?? [];
              final int? chosen = Provider.of<ProductReviewController>(context, listen: false).selectedProductId;

              return SingleChildScrollView(
                controller: _scrollController,
                child: PaginatedListViewWidget(
                  scrollController: _scrollController,
                  onPaginate: (int? offset) async {
                    await productProvider.getSellerProductList(
                      Provider.of<ProfileController>(context, listen: false).userInfoModel!.id.toString(), offset!, LocalizationController.apiLanguageCode(context), '',
                      filterSearchModel: FilterModel(
                        reload: false,
                      )
                    );
                  },
                  totalSize: productProvider.sellerProductModel?.totalSize,
                  offset: productProvider.sellerProductModel?.offset,
                  itemView: Column(children: [
                    for (final (int index, product) in products.indexed)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                        selected: product.id == chosen,
                        leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: CustomImageWidget(image: '${product.thumbnailFullUrl?.path}', width: 40, height: 40, fit: BoxFit.cover)),
                        title: Text(product.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
                        trailing: product.id == chosen ? Icon(Icons.check_rounded, size: 20, color: palette.primary) : null,
                        onTap: () => Provider.of<ProductReviewController>(context, listen: false).setReviewProductIndex(index, product.id, product.name, true),
                      ),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
