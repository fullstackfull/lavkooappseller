double _amount(Object? said) => double.tryParse('$said') ?? 0;

List<Map<String, dynamic>> _rows(Object? said) => <Map<String, dynamic>>[
      for (final Object? one in said is List ? said : const <Object?>[])
        if (one is Map) Map<String, dynamic>.from(one)
    ];

/// A group of businesses the platform made, to which a shop may give prices of its own.
class WholesaleGroup {
  const WholesaleGroup(
      {required this.id, required this.name, required this.prices});

  factory WholesaleGroup.fromJson(Map<String, dynamic> json) => WholesaleGroup(
      id: int.parse('${json['id']}'),
      name: '${json['name'] ?? ''}',
      prices: int.tryParse('${json['prices']}') ?? 0);

  static List<WholesaleGroup> listOf(Object? said) => <WholesaleGroup>[
        for (final Map<String, dynamic> one in _rows(said))
          WholesaleGroup.fromJson(one)
      ];

  final int id;
  final String name;

  /// How many prices this shop wrote for it.
  final int prices;
}

/// What a group pays for one piece, from so many pieces on.
class WholesaleStep {
  const WholesaleStep(
      {required this.id,
      required this.variant,
      required this.from,
      required this.price,
      required this.publicPrice,
      required this.isBelowCost,
      required this.isNoLower});

  factory WholesaleStep.fromJson(Map<String, dynamic> json) => WholesaleStep(
      id: int.parse('${json['id']}'),
      variant: '${json['variant'] ?? ''}',
      from: int.tryParse('${json['from_quantity']}') ?? 1,
      price: _amount(json['price']),
      publicPrice: _amount(json['public_price']),
      isBelowCost: json['is_below_cost'] == true,
      isNoLower: json['is_no_lower'] == true);

  final int id;

  /// Empty where it holds for every kind of the product.
  final String variant;
  final int from;
  final double price;
  final double publicPrice;
  final bool isBelowCost;
  final bool isNoLower;
}

/// A product of the shop, in the money it is priced in.
class WholesaleProduct {
  const WholesaleProduct(
      {required this.id,
      required this.name,
      required this.photo,
      required this.currency,
      required this.publicPrice,
      this.kinds = const <String>[],
      this.steps = const <WholesaleStep>[]});

  factory WholesaleProduct.fromJson(Map<String, dynamic> json) {
    final Object? photo = json['thumbnail_full_url'];

    return WholesaleProduct(
        id: int.parse('${json['id']}'),
        name: '${json['name'] ?? ''}',
        photo: photo is Map ? '${photo['path'] ?? ''}' : '',
        currency: '${json['currency'] ?? ''}',
        publicPrice: _amount(json['public_price']),
        kinds: <String>[
          for (final Object? kind
              in json['kinds'] as List? ?? const <Object?>[])
            '$kind'
        ],
        steps: <WholesaleStep>[
          for (final Map<String, dynamic> one in _rows(json['prices']))
            WholesaleStep.fromJson(one)
        ]);
  }

  static List<WholesaleProduct> listOf(Object? said) => <WholesaleProduct>[
        for (final Map<String, dynamic> one in _rows(said))
          WholesaleProduct.fromJson(one)
      ];

  final int id;
  final String name;
  final String photo;
  final String currency;
  final double publicPrice;
  final List<String> kinds;
  final List<WholesaleStep> steps;
}
