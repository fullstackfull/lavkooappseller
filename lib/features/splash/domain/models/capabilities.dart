/// What this shop has switched on for its sellers, as its server says it in the answer of the configuration.
///
/// The server's word is null where it says nothing of a feature, or says it in a shape this app does not read. The app then goes by the
/// setting it always went by.
class Capabilities {
  const Capabilities._(this._isOn);

  static const Capabilities none = Capabilities._(<String, bool>{});

  /// The shape of the block this app reads. A server raises it only where an older app would misread it.
  static const int understood = 1;

  static const String registration = 'seller_registration';
  static const String till = 'seller_till';
  static const String answersToReviews = 'seller_answers_reviews';
  static const String changesOfOrders = 'seller_changes_orders';

  final Map<String, bool> _isOn;

  factory Capabilities.fromConfig(dynamic config) {
    final block = config is Map ? config['capabilities'] : null;
    if (block is! Map) return none;
    final version = block['version'];
    final said = block['sellers'];
    if (version is! int || version > understood || said is! Map) return none;

    return Capabilities._(<String, bool>{
      for (final feature in said.entries)
        if (feature.value is bool) '${feature.key}': feature.value as bool,
    });
  }

  bool? says(String feature) => _isOn[feature];
}
