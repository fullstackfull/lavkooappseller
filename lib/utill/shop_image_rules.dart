/// An image a seller is asked for. The two forms that ask for shop images, registration and the shop form, name their
/// own slots from this list.
enum ShopImageSlot {
  profileImage,
  logo,
  banner,
  secondaryBanner,
  offerBanner,
}

/// What a form tells a seller about one slot: the ratio it wants, the file size it allows, and whether it is asked at all.
///
/// [isAsked] is stated here and read from nowhere. It used to follow `active_theme`, the one theme of the whole platform:
/// a shop sells in several markets and each of them has a theme of its own, so no theme may decide what a shop is asked
/// for (K-413). The answers are the ones the shop has always been given, because the server names no other theme than
/// `default`. A banner that is not asked for keeps its texts, and one that a shop stored earlier stays where it is.
///
/// A form that translates the ratio carries [ratioLabelKey]. The two extra banners of the shop form write the ratio the
/// same way in every language and carry [ratioLabel] instead. [sizeLabelKey] is always a translation key.
class ShopImageRule {
  const ShopImageRule.translatedRatio({
    required String this.ratioLabelKey,
    required this.sizeLabelKey,
    this.isAsked = true,
  }) : ratioLabel = null;

  const ShopImageRule.writtenRatio({
    required String this.ratioLabel,
    required this.sizeLabelKey,
    this.isAsked = true,
  }) : ratioLabelKey = null;

  final String? ratioLabelKey;
  final String? ratioLabel;
  final String sizeLabelKey;
  final bool isAsked;
}

/// The image rules of the two seller forms, keyed by image slot. A form reads its rule from here, so that a ratio, a
/// size and whether a slot is asked for are stated once, in one table, and no widget tree decides one for
/// itself.
///
/// The two forms disagree about the shop banner: registration states a ratio of 3:1 for it and the shop form 4:1. The
/// disagreement is theirs and is kept as it is; this table only moves it out of the widget trees, where it was invisible.
class ShopImageRules {
  const ShopImageRules._();

  static const Map<ShopImageSlot, ShopImageRule> _registration = <ShopImageSlot, ShopImageRule>{
    ShopImageSlot.profileImage: ShopImageRule.translatedRatio(
      ratioLabelKey: 'image_ratio',
      sizeLabelKey: 'image_size_2_mb',
    ),
    ShopImageSlot.logo: ShopImageRule.translatedRatio(
      ratioLabelKey: 'image_ratio',
      sizeLabelKey: 'image_size_2_mb',
    ),
    ShopImageSlot.banner: ShopImageRule.translatedRatio(
      ratioLabelKey: 'image_ratio3',
      sizeLabelKey: 'image_size_2_mb',
    ),
    ShopImageSlot.secondaryBanner: ShopImageRule.translatedRatio(
      ratioLabelKey: 'image_ratio3',
      sizeLabelKey: 'image_size_2_mb',
      isAsked: false,
    ),
  };

  static const Map<ShopImageSlot, ShopImageRule> _shopUpdate = <ShopImageSlot, ShopImageRule>{
    ShopImageSlot.logo: ShopImageRule.translatedRatio(
      ratioLabelKey: 'ratio_1_1',
      sizeLabelKey: 'jpg_png_less_then_1_mb',
    ),
    ShopImageSlot.banner: ShopImageRule.translatedRatio(
      ratioLabelKey: 'ratio_4_1',
      sizeLabelKey: 'jpg_png_less_then_1_mb',
    ),
    ShopImageSlot.secondaryBanner: ShopImageRule.writtenRatio(
      ratioLabel: '(3:1)',
      sizeLabelKey: 'image_size',
      isAsked: false,
    ),
    ShopImageSlot.offerBanner: ShopImageRule.writtenRatio(
      ratioLabel: '(7:1)',
      sizeLabelKey: 'image_size',
      isAsked: false,
    ),
  };

  static ShopImageRule inRegistration(ShopImageSlot slot) =>
      _registration[slot] ?? (throw ArgumentError.value(slot, 'slot', 'registration asks a seller for no such image'));

  static ShopImageRule inShopUpdate(ShopImageSlot slot) =>
      _shopUpdate[slot] ?? (throw ArgumentError.value(slot, 'slot', 'the shop form asks a seller for no such image'));

  static Iterable<ShopImageSlot> get registrationSlots => _registration.keys;

  static Iterable<ShopImageSlot> get shopUpdateSlots => _shopUpdate.keys;
}
