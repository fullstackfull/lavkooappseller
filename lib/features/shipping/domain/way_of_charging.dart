/// The three ways a shop may charge for delivery, by the names the server knows them by.
enum WayOfCharging {
  order('order_wise'),
  product('product_wise'),
  category('category_wise');

  const WayOfCharging(this.wire);

  /// The name of the server, which is also the word it is written with.
  final String wire;

  /// The sentence that says what it means.
  String get means => '${wire}_means';

  static WayOfCharging? of(String? wire) {
    for (final WayOfCharging way in values) {
      if (way.wire == wire) return way;
    }
    return null;
  }
}
