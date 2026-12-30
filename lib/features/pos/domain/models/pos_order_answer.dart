import 'package:dio/dio.dart';

/// What the server answered to a POS sale. It refuses a sale with HTTP 200 and no order number (a product that is not available, a digital product for a walk-in), so the status code alone
/// says nothing about whether a sale was recorded: the answer must name the order. An earlier version took every 200 for a sale, showed "order placed", emptied the cart, opened an invoice
/// of no order, and counted a queued sale the server had refused as synced.
class PosOrderAnswer {
  const PosOrderAnswer._();

  /// The flags the server sets on a 200 that is a REFUSAL and not a sale, as `POSController` sets them: a product that cannot be sold, a digital product
  /// for a walk-in customer, and a customer paying by wallet who has not got the money (`walletBalanceNeededResponse`).
  ///
  /// `need_balance` is named here rather than left to the absence of an order number. It was handled already -- a refusal carries no `order_id`, so the
  /// rule below answered correctly -- but by accident: the one refusal whose answer ever came to carry a number would have been read as a sale, the cart
  /// emptied and a queued sale counted as synced. A refusal the server names is a refusal whatever else the answer holds.
  static const List<String> _refusedOnTwoHundred = <String>[
    'product_not_available',
    'checkProductTypeForWalkingCustomer',
    'need_balance',
  ];

  /// Whether the answer says a sale was recorded: it names the order, and it is not one of the refusals that come with a 200.
  static bool isPlaced(dynamic data) {
    if (data is! Map) {
      return false;
    }
    if (_refusedOnTwoHundred.any((String refusal) => data[refusal] == true)) {
      return false;
    }

    return data['order_id'] != null;
  }

  /// Whether an answer, with its HTTP status, says a sale was recorded: the status is 200 and the answer names the order. It is the one rule the cart controller and the POS screen both ask, so that
  /// what happens to the cart after a sale cannot be decided by the status code alone.
  static bool isPlacedAnswer(
          {required int? statusCode, required dynamic data}) =>
      statusCode == 200 && isPlaced(data);

  /// Whether this is the shop's own application telling what became of the sale. A failure of the server, a request it gave up on, the page of
  /// whatever stands before it and half an answer tell nothing: the sale may have been recorded.
  static bool isClear(Response<dynamic> answer) {
    final int status = answer.statusCode ?? 0;
    if (status == 408 || status >= 500) return false;

    return switch (answer.data) {
      Map() || List() => true,
      final String said => said.trim().isNotEmpty &&
          '${answer.headers.value(Headers.contentTypeHeader)}'.contains('json'),
      _ => false,
    };
  }

  /// What the server said when it refused the sale, or null when it said nothing.
  static String? refusalMessage(dynamic data) {
    if (data is! Map) {
      return null;
    }
    final dynamic message = data['message'];

    return message is String && message.trim().isNotEmpty
        ? message.trim()
        : null;
  }
}
