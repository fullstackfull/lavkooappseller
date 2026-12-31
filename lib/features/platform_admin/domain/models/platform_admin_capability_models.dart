/// A part of the platform admin API that a grant may include, named the way the
/// server names it.
///
/// What the server enforces is what `GET /me` lists, so the app offers a screen
/// only when its capability is listed, and never decides this for itself.
enum PlatformCapability {
  overview('overview'),
  markets('markets'),
  alerts('alerts'),
  audit('audit'),
  sessions('sessions'),
  health('health'),
  reports('reports'),
  export('export'),
  orders('orders'),
  returns('returns'),
  products('products'),
  inventory('inventory'),
  sellers('sellers'),
  logistics('logistics'),
  configuration('configuration'),

  /// Assigning a support issue of one market to a named employee (GCC-20 level 2,
  /// L2-1). The first part of this API that is not a read, and the first whose
  /// name on the wire is not the name of its enum value -- which is why every
  /// value now carries its own.
  supportAssignment('support_assignment'),

  /// Asking a seller to review the stock of one of their products (GCC-20 level 2,
  /// L2-2). A request, never a write of stock, and apart from `products` and
  /// `inventory`, which READ the same rows.
  stockReviews('stock_reviews'),

  /// Recording that an operator has SEEN one of a market's alerts (GCC-20 level 2,
  /// L2-3). Apart from `alerts`, which is the READ: being shown every alert is not
  /// being trusted to put your name against one. It silences nothing.
  alertAcknowledgement('alert_acknowledgement'),

  /// Writing and reading one market's operational log -- the handover note one
  /// operator leaves the next (GCC-20 level 2, L2-4). Nothing is derived from a
  /// note, and the key is still its own: a log a stranger can write into is not
  /// a log.
  marketNotes('market_notes'),

  /// Changing one of a market's OPERATIONAL settings -- the three the server names
  /// and no other (GCC-20 level 2, L2-5). Apart from `configuration`, which READS
  /// a market's setup: being shown how a market is configured is not being trusted
  /// to change part of it.
  marketSettings('market_settings'),

  /// Deciding whether one shop's own DELEGATED tasks may be carried out by its
  /// team, in one market (GCC-20 level 2, L2-6). **The key buys a REQUIREMENT and
  /// never a grant**: an approval lets a permission the shop's owner already
  /// delegated go on applying, and withholding one only narrows. Apart from
  /// `sellers`, which READS a market's shops: being shown which shops sell in a
  /// market is not being trusted to decide what their teams may do in it.
  sellerTaskApprovals('seller_task_approvals'),

  /// What a market still lacks before it is sold in. It is only read (F-036).
  marketReadiness('market_readiness'),

  /// The daily management of the platform (F-036). The first of each kind READS its list, and every act is a key of its own.
  ownProducts('own_products'),
  productWords('product_words'),
  productPictures('product_pictures'),
  productVisibility('product_visibility'),
  productDrafts('product_drafts'),
  orderSteps('order_steps'),
  supportStatus('support_status'),
  banners('banners'),
  bannerWords('banner_words'),
  bannerPictures('banner_pictures'),
  bannerVisibility('banner_visibility'),
  bannerDrafts('banner_drafts'),
  couponDrafts('coupon_drafts'),
  campaignDrafts('campaign_drafts'),

  /// The themes of the markets (F-037): reading them, starting the first one of a market, and the kinds of change to a DRAFT.
  themes('themes'),
  themeWords('theme_words'),
  themeArrangement('theme_arrangement'),
  themeLook('theme_look'),
  themeDrafts('theme_drafts'),
  themeStarts('theme_starts'),
  themeAdditions('theme_additions'),

  /// What the owner allowed on 2026-12-26 (F-048), a key for each act: the filing, the price and the stock of the platform's
  /// own products, the offers, the coupons and the sets of products, and keeping, publishing and restoring a theme.
  productDetails('product_details'),
  productFigures('product_figures'),
  productPrices('product_prices'),
  productStock('product_stock'),
  offers('offers'),
  offerDrafts('offer_drafts'),
  offerChanges('offer_changes'),
  offerProducts('offer_products'),
  offerSwitch('offer_switch'),
  coupons('coupons'),
  couponChanges('coupon_changes'),
  couponSwitch('coupon_switch'),
  productSets('product_sets'),
  productSetDrafts('product_set_drafts'),
  productSetChanges('product_set_changes'),
  productSetSwitch('product_set_switch'),
  themeVersions('theme_versions'),
  themePublication('theme_publication'),
  themeRestoration('theme_restoration'),

  /// What the owner allowed on 2026-12-31 (SEL-04), a key for each act and none of them given to anybody as shipped:
  /// bringing an order to its end, saying who carries it, confirming the money of a transfer, and answering a customer.
  orderDelivery('order_delivery'),
  orderCancellation('order_cancellation'),
  riderAppointment('rider_appointment'),
  offlinePayments('offline_payments'),
  customerAnswers('customer_answers');

  const PlatformCapability(this.wireName);

  /// The name the SERVER uses, which is what `GET /me` lists and what the app
  /// must compare against. It is given per value rather than derived from the
  /// enum's own name, because the server's names are its own: `support_assignment`
  /// is two words to a reader and one identifier to Dart, and a comparison that
  /// guessed between them would silently withhold a part of the API an operator
  /// holds.
  final String wireName;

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
  /// The enum above is the server's parts (`PlatformAdminGrant::CAPABILITIES`) in
  /// the server's own order. `export`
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
      if (capability.wireName == value) return capability;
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
