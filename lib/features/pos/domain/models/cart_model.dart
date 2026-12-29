import 'package:syriacosmeticsmanger/features/product/domain/models/product_choice.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

class CartModel {
  double? _price;
  double? _discountAmount;
  int? _quantity;
  double? _taxAmount;
  String? _variant;
  Variation? _variation;
  String? _varientKey;
  double? _digitalVariationPrice;
  Product? _product;
  String? _taxModel;

  CartModel(
      double? price,
      double? discountAmount,
      int quantity,
      double? taxAmount,
      String? variant,
      Variation? variation,
      String? varientKey,
      double? digitalVariationPrice,
      Product? product,
      String? taxModel
      ) {
    _price = price;
    _discountAmount = discountAmount;
    _quantity = quantity;
    _taxAmount = taxAmount;
    _variation = variation;
    _varientKey = varientKey;
    _digitalVariationPrice = digitalVariationPrice;
    _variant = variant;
    _product = product;
    _taxModel = taxModel;
  }

  /// One piece of a product, in the kind it comes in or in the one that was chosen.
  CartModel.of(Product product, {ProductChoice? choice, int quantity = 1})
      : this(product.unitPrice, product.discount, quantity, product.tax, choice?.variation?.type, choice?.variation, choice?.file?.variantKey, choice?.file?.price, product, product.taxModel);

  double? get price => _price;
  double? get discountAmount => _discountAmount;
  // ignore: unnecessary_getters_setters
  int? get quantity => _quantity;
  // ignore: unnecessary_getters_setters
  set quantity(int? qty) => _quantity = qty;
  double? get taxAmount => _taxAmount;
  Product? get product => _product;
  Variation? get variation => _variation;
  String? get varientKey => _varientKey;
  double? get digitalVariationPrice => _digitalVariationPrice;
  String? get variant => _variant;
  String? get taxModel=> _taxModel;

  /// What one piece costs before anything is taken off: a shade, a size or a kind of file may have a price of its own.
  double get unitPrice => _variation?.price ?? _digitalVariationPrice ?? _price ?? 0;

  double get worth => unitPrice * (_quantity ?? 0);

  /// Without the tax, where the price holds it.
  double get worthWithoutTax => _taxIsInThePrice ? worth - worth * (_product?.tax ?? 0) / 100 : worth;
  bool get _taxIsInThePrice => _product?.taxModel == 'include';

  /// What is taken off one piece: a clearance sale that is running comes before the discount of the product.
  double get takenOffOne {
    final ClearanceSale? sale = _product?.clearanceSale;
    final bool isInTheSale = sale?.isActive == 1;
    final double discount = (isInTheSale ? sale!.discountAmount : _product?.discount) ?? 0;
    final bool isAnAmount = (isInTheSale ? sale!.discountType : _product?.discountType) == 'flat';

    return isAnAmount ? discount : discount / 100 * unitPrice;
  }

  double get takenOff => takenOffOne * (_quantity ?? 0);
  double get toPay => worth - takenOff;

  /// Its shade, its size or its kind of file, as the server calls it; nothing for a product that comes in one kind.
  String? get kind => <String?>[_variant, _varientKey].where((String? name) => name?.isNotEmpty ?? false).firstOrNull;

  /// Files are never used up; of anything else there are as many as stand on the shelf.
  int? get most => _product?.productType == 'digital' ? null : _variation?.qty ?? _product?.currentStock;

  bool isTheSameAs(CartModel other) => _product?.id == other.product?.id && kind == other.kind;

  CartModel.fromJson(Map<String, dynamic> json) {
    _price = doubleOf(json['price']);
    _discountAmount = doubleOf(json['discount_amount']);
    _quantity = json['quantity'];
    _taxAmount = doubleOf(json['tax_amount']);
    _variation = json['variation'] != null ? Variation.fromJson(json['variation']) : null;
    _variant = json['variant'];
    _varientKey = json['variant_key'];
    _digitalVariationPrice = doubleOf(json['digital_variation_price']);
    if (json['product'] != null) {
      _product = Product.fromJson(json['product']);
    }
    _taxModel = json['tax_model'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['price'] = _price;
    data['discount_amount'] = _discountAmount;
    data['quantity'] = _quantity;
    data['tax_amount'] = _taxAmount;
    data['variation'] = _variation;
    data['variant'] = _variant;
    data['product'] = _product!.toJson();
    data['tax_model'] = _taxModel;
    data['variant_key'] = _varientKey;
    data['digital_variation_price'] = _digitalVariationPrice;
    return data;
  }
}


