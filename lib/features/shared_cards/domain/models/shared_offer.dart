/// A product as every customer reads it, whoever sells it.
class SharedProduct {
  const SharedProduct(
      {required this.id,
      required this.name,
      this.barcode = '',
      this.brand = '',
      this.photo = ''});

  static SharedProduct? of(Object? told) {
    if (told is! Map) return null;
    final Object? photo = told['thumbnail_full_url'];

    return SharedProduct(
      id: int.tryParse('${told['id']}') ?? 0,
      name: '${told['name'] ?? ''}',
      barcode: '${told['barcode'] ?? ''}',
      brand: '${told['brand'] ?? ''}',
      photo: photo is Map ? '${photo['path'] ?? ''}' : '',
    );
  }

  final int id;
  final String name;
  final String barcode;
  final String brand;
  final String photo;
}

/// A product of the shop that shares its card with the products of other sellers.
class SharedOffer {
  const SharedOffer(
      {required this.id,
      required this.product,
      required this.sellers,
      required this.place,
      required this.why,
      this.price = 0,
      this.delivery = 0});

  factory SharedOffer.fromJson(Map<dynamic, dynamic> json) => SharedOffer(
        id: int.tryParse('${json['id']}') ?? 0,
        product: SharedProduct.of(json['product']),
        sellers: int.tryParse('${json['sellers']}') ?? 0,
        place: int.tryParse('${json['place']}'),
        why: '${json['why']}',
        price: double.tryParse('${json['price']}') ?? 0,
        delivery: double.tryParse('${json['delivery']}') ?? 0,
      );

  final int id;
  final SharedProduct? product;
  final int sellers;

  /// None while customers do not see it.
  final int? place;

  /// One reason: `first`, or what the one before it is better in.
  final String why;
  final double price;
  final double delivery;
}

/// What the shop asked for: that its product and another one are the same article.
class SharedRequest {
  const SharedRequest(
      {required this.id,
      required this.status,
      this.reason = '',
      this.product,
      this.withProduct});

  factory SharedRequest.fromJson(Map<dynamic, dynamic> json) => SharedRequest(
        id: int.tryParse('${json['id']}') ?? 0,
        status: '${json['status']}',
        reason: '${json['reason'] ?? ''}',
        product: SharedProduct.of(json['product']),
        withProduct: SharedProduct.of(json['with_product']),
      );

  final int id;

  /// `waiting`, `joined`, `refused`, `withdrawn` or `separated`.
  final String status;
  final String reason;
  final SharedProduct? product;
  final SharedProduct? withProduct;

  bool get isWaiting => status == 'waiting';
}
