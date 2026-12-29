import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a card, a sheet and a page say of one order, so that all of them say it alike.
extension OrderFacts on Order {
  bool get isOfTheTill => orderType == 'POS';
  bool get isPaid => paymentStatus == 'paid';

  /// It still has a way before it: it waits, is prepared or travels.
  bool get isUnderWay => const <String>{
        'pending',
        'confirmed',
        'processing',
        'out_for_delivery'
      }.contains(orderStatus);

  BillingAddressData? get _address => shippingAddressData ?? billingAddressData;

  bool get _isOfAGuest => isGuest ?? false;

  /// Who ordered, or null where neither an account nor an address names anybody.
  String? customerName(BuildContext context) {
    final String name = _isOfAGuest
        ? _address?.contactPersonName ?? ''
        : '${customer?.fName ?? ''} ${customer?.lName ?? ''}'.trim();
    if (name.isNotEmpty) return name;
    if (isOfTheTill) return getTranslated('sold_at_the_till', context);
    return _isOfAGuest ? getTranslated('guest_customer', context) : null;
  }

  String get customerPhone =>
      (_isOfAGuest ? _address?.phone : customer?.phone) ?? '';

  String get customerEmail =>
      (_isOfAGuest ? _address?.email : customer?.email) ?? '';

  /// The customer of the till who gave no name has no number either.
  bool get canBeReached =>
      customerId != 0 && (customerPhone.isNotEmpty || customerEmail.isNotEmpty);

  /// How it is paid for. A way this app has no word for keeps its own name.
  String paymentInWords(BuildContext context) {
    final String way = paymentMethod ?? '';
    final String words = getTranslated(way, context) ?? way;
    return words == way ? way.toTitleCase() : words;
  }

  int get pieces => (orderDetails ?? const <OrderDetailsModel>[])
      .fold(0, (int sum, OrderDetailsModel goods) => sum + (goods.qty ?? 0));

  List<String> get photos => <String>[
        for (final OrderDetailsModel goods
            in orderDetails ?? const <OrderDetailsModel>[])
          goods.goodsPhoto ?? '',
      ];
}
