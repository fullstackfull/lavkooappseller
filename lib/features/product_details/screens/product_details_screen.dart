import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/inventory_view.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_details_review_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_details_widget.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One product in the eyes of its shop: what buyers see of it, what they say about it and how much of it is left.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, this.productModel, this.travels});

  /// As the page it was opened from knows it. It is read again here, and is then drawn as the server has it now.
  final Product? productModel;

  /// What names its picture on the page it was opened from, from where it flies here.
  final Object? travels;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

enum _Part {
  product('the_product'),
  reviews('reviews'),
  stock('stock');

  const _Part(this.name);

  final String name;
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late final ProductDetailsController _details =
      context.read<ProductDetailsController>();
  _Part _shown = _Part.product;

  int? get _id => widget.productModel?.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() => Future.wait<void>(<Future<void>>[
        _details.getProductDetails(_id),
        context
            .read<ProductReviewController>()
            .getProductWiseReviewList(context, 1, _id),
        context.read<CategoryController>().getCategoryList(
            context, null, LocalizationController.apiLanguageCode(context)),
      ]);

  @override
  Widget build(BuildContext context) {
    final Product? product = context.select<ProductDetailsController, Product?>(
        (ProductDetailsController details) =>
            details.productDetails?.id == _id && _id != null
                ? details.productDetails
                : widget.productModel);
    final bool isKnown = product?.name != null;

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('product_details', context)),
      body: !isKnown
          ? LavkooUnreadWidget(
              why: context.select<ProductDetailsController, String?>(
                  (ProductDetailsController details) => details.whyNotRead()),
              again: _load,
              waiting: const LavkooBonesWidget(
                  height: 420, count: 2, of: LavkooBones.stage),
            )
          : Column(children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: LavkooSegmentsWidget<_Part>(
                  segments: <_Part, String>{
                    for (final _Part part in _Part.values)
                      part: getTranslated(part.name, context)!,
                  },
                  chosen: _shown,
                  onChosen: (_Part part) => setState(() => _shown = part),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: LavkooMotion.of(context).duration,
                  child: KeyedSubtree(
                      key: ValueKey<_Part>(_shown), child: _part(product!)),
                ),
              ),
            ]),
      bottomNavigationBar: isKnown && _shown == _Part.product
          ? LavkooBottomBarWidget(children: <Widget>[
              FilledButton.icon(
                onPressed: () => ProductActionsWidget.edit(product!),
                icon: const Icon(Icons.edit_outlined, size: 20),
                label: Text(getTranslated('edit_product', context)!),
              ),
            ])
          : null,
    );
  }

  Widget _part(Product product) => switch (_shown) {
        _Part.product => RefreshIndicator(
            onRefresh: _load,
            child: ProductDetailsWidget(
              product: product,
              known: widget.productModel!,
              travels: widget.travels,
            ),
          ),
        _Part.reviews => ProductReviewWidget(productModel: product),
        _Part.stock => InventoryView(
            productId: product.id,
            productName: product.name,
            currentStock: product.currentStock ?? 0,
            onCorrected: () => _details.getProductDetails(_id),
          ),
      };
}
