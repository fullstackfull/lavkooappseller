/// Who is signed in, as far as the sales this phone could not send are concerned (K-12).
///
/// Read out of `GET api/v3/seller/seller-center/security/me`. A server that takes write-offs says so there; one that does not, an
/// older one included, says nothing, and the app then keeps the rule it had.
class UnsentSaleAuthority {
  const UnsentSaleAuthority({
    required this.serverTakesWriteOffs,
    required this.person,
    this.isOwner = false,
    this.permissions = const <String>{},
    this.permissionsByMarket = const <String, Set<String>>{},
  });

  /// Nobody was read: no answer yet, or one that cannot be understood.
  const UnsentSaleAuthority.unread({required bool serverTakesWriteOffs})
      : this(serverTakesWriteOffs: serverTakesWriteOffs, person: null);

  static const String permission = 'unsent_sales.write_off';

  /// The name the owner is written under on a sale; an employee is written under their id.
  static const String owner = 'owner';

  static UnsentSaleAuthority? fromPrincipal(Object? answer) {
    if (answer is! Map) {
      return null;
    }

    final Object? staffId = answer['staff_id'];
    final bool isOwner = answer['principal_type'] == 'owner';
    final Object? byMarket = answer['permissions_by_market'];

    return UnsentSaleAuthority(
      serverTakesWriteOffs: answer['unsent_sales_can_be_written_off'] == true,
      person: isOwner ? owner : staffId?.toString(),
      isOwner: isOwner,
      permissions: _keys(answer['permissions']),
      permissionsByMarket: <String, Set<String>>{
        if (byMarket is Map)
          for (final MapEntry<Object?, Object?> market in byMarket.entries)
            '${market.key}': _keys(market.value),
      },
    );
  }

  static Set<String> _keys(Object? keys) =>
      keys is List ? keys.whereType<String>().toSet() : <String>{};

  final bool serverTakesWriteOffs;

  /// The person, or null while nobody was read.
  final String? person;
  final bool isOwner;
  final Set<String> permissions;
  final Map<String, Set<String>> permissionsByMarket;

  /// Whether the person may write off a sale of [market], the storefront it was taken in. The server asks again; this only decides
  /// whether the button is drawn.
  bool mayWriteOffIn(String? market) =>
      serverTakesWriteOffs &&
      person != null &&
      (isOwner ||
          (permissionsByMarket[market] ?? permissions).contains(permission));
}
