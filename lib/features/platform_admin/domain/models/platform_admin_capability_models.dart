/// A part of the platform admin API that a grant may include, named the way the
/// server names it.
///
/// What the server enforces is what `GET /me` lists, so the app offers a screen
/// only when its capability is listed, and never decides this for itself.
enum PlatformCapability {
  overview,
  markets,
  alerts,
  audit,
  sessions,
  health,
  reports,
  export,
  orders,
  returns,
  products,
  inventory,
  sellers,
  logistics,
  configuration;

  /// What a grant that names NO capability has.
  ///
  /// NOT every capability this version of the app knows, and it must never
  /// become that. The server gives a grant that names none only the five parts
  /// that existed when grants began; everything added since is in
  /// `PlatformAdminGrant::NOT_GIVEN_BY_DEFAULT` and is given only to a grant
  /// that NAMES it, so that nobody acquires a part of the API because a release
  /// shipped. Adding a name to the enum above therefore adds nothing here. The
  /// same answer also fits a server too old to have capabilities at all, which
  /// is the other way this set is reached: such a server serves none of the
  /// later endpoints, so offering their screens would be offering a 404.
  ///
  /// The enum above is the server's fifteen parts
  /// (`PlatformAdminGrant::CAPABILITIES`) in the server's own order. `export`
  /// is among them and is NOT among the five: it is the one part that takes a
  /// market's rows off the platform, so a grant acquires it by naming it and
  /// in no other way. A name this version has not got is dropped by [parse],
  /// which is the safe reading -- a part the app cannot show is a part it must
  /// not offer.
  ///
  /// A capability is not a tab. The screens are a hand-written list of their
  /// own, so naming a part here lets the app ASK for it and puts nothing in
  /// front of anyone; `markets` has been named here with no tab of its own
  /// since the shell began.
  static const Set<PlatformCapability> every = <PlatformCapability>{
    PlatformCapability.overview,
    PlatformCapability.markets,
    PlatformCapability.alerts,
    PlatformCapability.audit,
    PlatformCapability.sessions,
  };

  /// The capability the server named, or null for a name this version of the app has never heard of.
  static PlatformCapability? parse(Object? value) {
    for (final PlatformCapability capability in PlatformCapability.values) {
      if (capability.name == value) return capability;
    }
    return null;
  }

  /// What the `capabilities` member of `GET /me` says. An answer without the member comes from a
  /// server that has no capabilities yet, so every part is open. A member that is not a list is read the way the
  /// server reads a value it cannot read: as none, and never as every one.
  static Set<PlatformCapability> fromJson(Object? value) {
    if (value == null) return every;
    if (value is! List) return const <PlatformCapability>{};

    return value.map(parse).whereType<PlatformCapability>().toSet();
  }
}
