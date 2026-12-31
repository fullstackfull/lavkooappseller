import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

/// What the seller wants to be different on a product that is on sale, and what the platform answered. Buyers see the product as it was until then.
class WaitingChange {
  const WaitingChange._({
    required this.id,
    required this.isWaiting,
    required this.parts,
    required this.reason,
    required Map<String, dynamic> asked,
  }) : _asked = asked;

  /// Nothing for a server that says nothing of it, or a product of which nothing is open.
  static WaitingChange? of(Map<String, dynamic> product) {
    final Object? change = product['waiting_change'];
    if (change is! Map<String, dynamic> || change['id'] is! int) return null;

    return WaitingChange._(
      id: change['id'] as int,
      isWaiting: change['state'] == 'waiting',
      parts: '${change['said'] ?? ''}',
      reason: change['reason'] as String?,
      asked: _withIts(product, change['values']),
    );
  }

  final int id;

  /// It waits for the platform. Otherwise the platform refused it.
  final bool isWaiting;

  /// The changed parts, named by the server in the language of the reader.
  final String parts;
  final String? reason;
  final Map<String, dynamic> _asked;

  /// The product as the seller wants it, for a form that goes on from there.
  Product get product => Product.fromJson(_asked);

  static const List<String> _categories = <String>[
    'category_id',
    'sub_category_id',
    'sub_sub_category_id',
  ];

  static Map<String, dynamic> _withIts(
      Map<String, dynamic> product, Object? values) {
    if (values is! Map<String, dynamic>) return product;

    return <String, dynamic>{
      ...product,
      for (final String key in const <String>[
        'name',
        'details',
        'thumbnail',
        'thumbnail_full_url',
        'images_full_url',
        'color_images_full_url',
        'brand_id',
        'video_url',
      ])
        if (values.containsKey(key)) key: values[key],
      if (values.containsKey(_categories.first))
        'category_ids': <Map<String, dynamic>>[
          for (final (int place, String key) in _categories.indexed)
            if (values[key] != null)
              <String, dynamic>{'id': values[key], 'position': place + 1},
        ],
    };
  }
}
