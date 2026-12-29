import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/refused_listing_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/screens/brand_claims_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_screen.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_details_screen.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Turns what waits into the place where it is put right.
///
/// `open_product` lands on the editor and not on a page to read: every article that waits asks for an
/// edit. A refused listing shows its reasons first.
class InsightActionHandler {
  const InsightActionHandler._();

  static Future<void> open(
      BuildContext context, SellerInsightModel insight) async {
    if (insight.title == 'insight_product_rejected') {
      final bool edit = await showLavkooSheet<bool>(
              context, (_) => RefusedListingWidget(insight: insight)) ??
          false;
      if (!edit || !context.mounted) return;
    }

    if (insight.actionKey == 'open_product') {
      final int? productId = _idFrom(insight.actionParams['product_id']) ??
          insight.entityIdAsInt;
      if (productId != null) await _openProduct(context, productId);
      return;
    }

    final Widget? page = _pageOf(insight);
    if (page != null) {
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => page));
    }
  }

  static Widget? _pageOf(SellerInsightModel insight) {
    switch (insight.actionKey) {
      case 'open_order':
        final int? orderId = _idFrom(insight.actionParams['order_id']) ??
            insight.entityIdAsInt;
        return orderId == null ? null : OrderDetailsScreen(orderId: orderId);
      case 'open_refund':
        final int? refundId =
            _idFrom(insight.actionParams['refund_request_id']) ??
                insight.entityIdAsInt;
        return refundId == null
            ? null
            : RefundDetailsScreen(
                fromNotification: true,
                refundModel: RefundModel(id: refundId));
      case 'open_statement':
        return const StatementScreen();
      case 'open_brand_claims':
        return const BrandClaimsScreen();
      case 'open_products':
        return const ProductListMenuScreen();
      default:
        return null;
    }
  }

  /// Loads the product before opening the editor.
  ///
  /// The editor reads real fields off the product it is given (unit, code, product type), so a stub
  /// built from an id alone would open a form that quietly disagrees with the record behind it.
  static Future<void> _openProduct(BuildContext context, int productId) async {
    final ProductDetailsController details =
        context.read<ProductDetailsController>();

    await details.getProductDetails(productId);
    if (!context.mounted) return;

    if (details.productDetails == null) {
      showCustomSnackBarWidget(
          getTranslated('product_not_found', context), context,
          sanckBarType: SnackBarType.error);
      return;
    }

    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) =>
          AddProductTabView(product: details.productDetails, fromHome: false),
    ));
  }

  static int? _idFrom(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '');
}
