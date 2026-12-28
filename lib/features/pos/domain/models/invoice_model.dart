import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// One line of who sold the goods, in the words every other copy of the order's invoice prints it with.
class InvoiceIssuerLine {
  InvoiceIssuerLine.fromJson(Map<String, dynamic> json)
      : label = json['label']?.toString(),
        value = json['value']?.toString() ?? '';

  final String? label;
  final String value;

  String get asPrinted => label == null ? value : '$label: $value';
}

/// A sale of the counter as the server keeps it. An older one may lack any part of it.
class InvoiceModel {
  InvoiceModel.fromJson(Map<String, dynamic> json)
      : orderAmount = doubleOf(json['order_amount']),
        paidAmount = doubleOf(json['paid_amount']),
        totalTaxAmount = doubleOf(json['total_tax_amount']),
        discountAmount = doubleOf(json['discount_amount']),
        extraDiscount = doubleOf(json['extra_discount']),
        extraDiscountType = json['extra_discount_type']?.toString(),
        paymentMethod = json['payment_method']?.toString(),
        currencyCode = json['currency_code']?.toString(),
        createdAt = json['created_at']?.toString(),
        invoiceNumber = json['invoice_number']?.toString(),
        issuerLines = <InvoiceIssuerLine>[
          for (final dynamic line in json['invoice_issuer'] ?? <dynamic>[])
            InvoiceIssuerLine.fromJson(line),
        ],
        lines = <InvoiceLine>[
          for (final dynamic line in json['details'] ?? <dynamic>[])
            InvoiceLine.fromJson(line),
        ];

  final double? orderAmount;
  final double? paidAmount;
  final double? totalTaxAmount;

  /// What a coupon took off.
  final double? discountAmount;

  /// What the cashier took off, as a share of the goods where [extraDiscountType] is `percent`.
  final double? extraDiscount;
  final String? extraDiscountType;
  final String? paymentMethod;
  final String? currencyCode;
  final String? createdAt;

  /// The legal company that sold it and the number of that company's invoice (GCC-13, D1-03). The server names neither for a sale that records no
  /// company, nor a number while numbering is off, and the receipt then says what it always said.
  final List<InvoiceIssuerLine> issuerLines;
  final String? invoiceNumber;
  final List<InvoiceLine> lines;
}

/// Some pieces of one product on the receipt, at the price they were sold for.
class InvoiceLine {
  InvoiceLine.fromJson(Map<String, dynamic> json)
      : name = json['product_details']?['name']?.toString(),
        picture = _pictureOf(json['product_details']),
        kind = json['variant']?.toString() ?? '',
        quantity = intOf(json['qty']) ?? 0,
        price = doubleOf(json['price']) ?? 0,
        discount = doubleOf(json['discount']) ?? 0;

  final String? name;
  final String? picture;

  /// The shade or size that was sold, or nothing for a product without a choice.
  final String kind;
  final int quantity;
  final double price;

  /// Off all pieces of the line together.
  final double discount;

  double get total => price * quantity;

  static String? _pictureOf(Object? product) {
    final Object? picture =
        product is Map ? product['thumbnail_full_url'] : null;
    return picture is Map<String, dynamic>
        ? ImageFullUrl.fromJson(picture).path
        : null;
  }
}
