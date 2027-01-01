/// One parcel the platform sends for this order: how it stands, which of this shop's own goods lie in it and the number it is followed by.
///
/// The server writes the state in the language of the request and leaves out whoever carries it, what it costs and the goods of other shops.
class OrderParcelModel {
  const OrderParcelModel({
    required this.number,
    required this.state,
    required this.stateInWords,
    required this.goods,
    this.trackingNumber,
    this.trackingPage,
  });

  factory OrderParcelModel.fromJson(Map<String, dynamic> json) =>
      OrderParcelModel(
        number: int.tryParse('${json['number']}') ?? 0,
        state: _text(json['state']) ?? '',
        stateInWords: _text(json['state_label']) ?? '',
        trackingNumber: _text(json['tracking_number']),
        trackingPage: _page(json['tracking_url']),
        goods: <({String name, int quantity})>[
          if (json['items'] case final List<dynamic> items)
            for (final Map<dynamic, dynamic> item
                in items.whereType<Map<dynamic, dynamic>>())
              (
                name: _text(item['name']) ?? '',
                quantity: int.tryParse('${item['quantity']}') ?? 1
              ),
        ],
      );

  /// The parcels out of the server's answer. A server that does not know the question, and a shop that did not turn it on, have none.
  static List<OrderParcelModel> listFrom(Object? body) {
    final Object? parcels = body is Map ? body['parcels'] : null;

    return <OrderParcelModel>[
      if (parcels is List)
        for (final Map<dynamic, dynamic> parcel
            in parcels.whereType<Map<dynamic, dynamic>>())
          OrderParcelModel.fromJson(Map<String, dynamic>.from(parcel)),
    ];
  }

  final int number;
  final String state;
  final String stateInWords;
  final List<({String name, int quantity})> goods;
  final String? trackingNumber;
  final Uri? trackingPage;

  static String? _text(Object? value) {
    final String text = '${value ?? ''}'.trim();

    return text.isEmpty ? null : text;
  }

  static Uri? _page(Object? value) {
    final Uri? page = Uri.tryParse(_text(value) ?? '');

    return page != null && page.isScheme('https') && page.host.isNotEmpty
        ? page
        : null;
  }
}
