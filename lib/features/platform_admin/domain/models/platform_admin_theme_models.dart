import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// One version of a theme: the one customers see, a draft, or one that was replaced.
class PlatformThemeVersion {
  static const String published = 'published';
  static const String draft = 'draft';

  final int id;
  final String label;
  final String state;
  final DateTime? createdAt;
  final DateTime? publishedAt;

  const PlatformThemeVersion({
    required this.id,
    required this.label,
    required this.state,
    this.createdAt,
    this.publishedAt,
  });

  factory PlatformThemeVersion.fromJson(Map<String, dynamic> json) =>
      PlatformThemeVersion(
        id: PlatformJson.count(json['id']),
        label: PlatformJson.string(json['label']) ?? '',
        state: PlatformJson.string(json['state']) ?? '',
        createdAt: PlatformJson.moment(json['created_at']),
        publishedAt: PlatformJson.moment(json['published_at']),
      );

  static PlatformThemeVersion? orNone(Object? value) => value is Map
      ? PlatformThemeVersion.fromJson(PlatformJson.map(value))
      : null;
}

/// The theme one market is served, as the server lists it. The markets are the server's list and never one of the app's.
class PlatformMarketTheme {
  final String market;
  final bool canBeEdited;
  final String? name;

  /// False for a market that is served the theme of another one.
  final bool isOwn;
  final PlatformThemeVersion? published;
  final PlatformThemeVersion? draft;

  const PlatformMarketTheme({
    required this.market,
    required this.canBeEdited,
    required this.isOwn,
    this.name,
    this.published,
    this.draft,
  });

  factory PlatformMarketTheme.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> theme = PlatformJson.map(json['theme']);

    return PlatformMarketTheme(
      market: PlatformJson.string(json['market']) ?? '',
      canBeEdited: PlatformJson.flag(json['can_be_edited']),
      name: PlatformJson.string(theme['name']),
      isOwn: PlatformJson.flag(theme['is_own']),
      published: PlatformThemeVersion.orNone(json['published']),
      draft: PlatformThemeVersion.orNone(json['draft']),
    );
  }
}

/// Which draft is being changed, what it was like when it was read, and how many steps can be taken back or again.
///
/// The [stamp] goes back with every change. The server refuses a change made over a draft that is no longer the one the stamp is of.
class PlatformThemeStamp {
  final int draftId;
  final String stamp;
  final int undo;
  final int redo;

  /// The section this change put on the page, where it put one.
  final int? addedSectionId;

  const PlatformThemeStamp(
      {required this.draftId,
      required this.stamp,
      required this.undo,
      required this.redo,
      this.addedSectionId});

  factory PlatformThemeStamp.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> steps = PlatformJson.map(json['steps']);

    return PlatformThemeStamp(
      draftId: PlatformJson.count(json['draft_id']),
      stamp: PlatformJson.string(json['stamp']) ?? '',
      undo: PlatformJson.count(steps['undo']),
      redo: PlatformJson.count(steps['redo']),
      addedSectionId: PlatformJson.integer(json['section_id']),
    );
  }
}

/// Something of a draft that stands in the way of publishing it, or is worth knowing before.
class PlatformThemeProblem {
  final String page;
  final String section;
  final String reason;
  final String remedy;

  const PlatformThemeProblem(
      {required this.page,
      required this.section,
      required this.reason,
      required this.remedy});

  static List<PlatformThemeProblem> listFrom(Object? value) =>
      <PlatformThemeProblem>[
        for (final Map<String, dynamic> row in PlatformJson.maps(value))
          PlatformThemeProblem(
            page: PlatformJson.string(row['page']) ?? '',
            section: PlatformJson.string(row['section']) ?? '',
            reason: PlatformJson.string(row['reason']) ?? '',
            remedy: PlatformJson.string(row['remedy']) ?? '',
          ),
      ];
}

/// What publishing would change: the draft, the versions customers see on the website and in the apps, and what the
/// server found in the draft. The versions seen here go back with the act, and another one by then is refused.
class PlatformThemePublication {
  final PlatformThemeVersion? draft;
  final String stamp;
  final PlatformThemeVersion? onWebsite;
  final PlatformThemeVersion? inApps;

  /// The open markets whose customers see this theme: its own, and those without a theme of their own.
  final List<String> markets;

  /// Whether the operator sees every one of [markets], which a publish needs.
  final bool isTheirs;

  /// The surfaces that can be published apart, and none where they are always published together.
  final List<String> surfaces;
  final List<PlatformThemeProblem> blocking;
  final List<PlatformThemeProblem> warnings;

  const PlatformThemePublication({
    required this.stamp,
    required this.surfaces,
    required this.blocking,
    required this.warnings,
    this.markets = const <String>[],
    this.isTheirs = true,
    this.draft,
    this.onWebsite,
    this.inApps,
  });

  static const String website = 'web';
  static const String apps = 'app';

  bool get isReady => draft != null && blocking.isEmpty;

  bool get canBePublished => isReady && isTheirs;

  factory PlatformThemePublication.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> live = PlatformJson.map(json['live']);

    return PlatformThemePublication(
      draft: PlatformThemeVersion.orNone(json['draft']),
      stamp:
          PlatformJson.string(PlatformJson.map(json['draft'])['stamp']) ?? '',
      onWebsite: PlatformThemeVersion.orNone(live['web']),
      inApps: PlatformThemeVersion.orNone(live['app']),
      markets: PlatformJson.strings(json['markets']),
      isTheirs: json['may_publish'] != false,
      surfaces: PlatformJson.strings(json['surfaces']),
      blocking: PlatformThemeProblem.listFrom(json['blocking']),
      warnings: PlatformThemeProblem.listFrom(json['warnings']),
    );
  }
}

/// A ready-made theme a market can start from.
class PlatformReadyTheme {
  final String key;
  final String name;
  final String about;
  final String? picture;
  final List<String> pages;
  final int sections;

  /// The kinds of category the shop has nothing for, whose sections would not come along.
  final List<String> leftOut;

  const PlatformReadyTheme({
    required this.key,
    required this.name,
    required this.about,
    required this.pages,
    required this.sections,
    required this.leftOut,
    this.picture,
  });

  factory PlatformReadyTheme.fromJson(Map<String, dynamic> json) =>
      PlatformReadyTheme(
        key: PlatformJson.string(json['key']) ?? '',
        name: PlatformJson.string(json['name']) ?? '',
        about: PlatformJson.string(json['about']) ?? '',
        picture: PlatformJson.string(json['picture']),
        pages: PlatformJson.strings(json['pages']),
        sections: PlatformJson.count(json['sections']),
        leftOut: PlatformJson.strings(json['left_out']),
      );
}

/// The theme customers of another market of this operator see.
class PlatformThemeOfAnother {
  final String market;
  final String name;
  final String version;
  final int sections;

  const PlatformThemeOfAnother({
    required this.market,
    required this.name,
    required this.version,
    required this.sections,
  });

  factory PlatformThemeOfAnother.fromJson(Map<String, dynamic> json) =>
      PlatformThemeOfAnother(
        market: PlatformJson.string(json['market']) ?? '',
        name: PlatformJson.string(json['name']) ?? '',
        version: PlatformJson.string(json['version']) ?? '',
        sections: PlatformJson.count(json['sections']),
      );
}

/// What a market without a theme of its own can start from.
class PlatformThemeStarts {
  final List<PlatformReadyTheme> readyMade;
  final List<PlatformThemeOfAnother> others;

  const PlatformThemeStarts({required this.readyMade, required this.others});

  factory PlatformThemeStarts.fromJson(Map<String, dynamic> json) =>
      PlatformThemeStarts(
        readyMade: PlatformJson.maps(json['starters'])
            .map(PlatformReadyTheme.fromJson)
            .toList(),
        others: PlatformJson.maps(json['themes'])
            .map(PlatformThemeOfAnother.fromJson)
            .toList(),
      );
}

/// What did not come along when a market was given its first draft.
class PlatformThemeStarted {
  final List<String> leftOut;
  final int products;
  final int pictures;
  final int banners;

  const PlatformThemeStarted({
    required this.leftOut,
    required this.products,
    required this.pictures,
    required this.banners,
  });

  bool get isWhole =>
      leftOut.isEmpty && products == 0 && pictures == 0 && banners == 0;

  factory PlatformThemeStarted.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> notBrought =
        PlatformJson.map(json['not_brought']);

    return PlatformThemeStarted(
      leftOut: PlatformJson.strings(json['left_out']),
      products: PlatformJson.count(notBrought['products']),
      pictures: PlatformJson.count(notBrought['pictures']),
      banners: PlatformJson.count(notBrought['banners']),
    );
  }
}

/// A ready-made section of the library of the web editor.
class PlatformThemePart {
  final String key;
  final String name;
  final String about;
  final String? picture;

  const PlatformThemePart({
    required this.key,
    required this.name,
    required this.about,
    this.picture,
  });

  factory PlatformThemePart.fromJson(Map<String, dynamic> json) =>
      PlatformThemePart(
        key: PlatformJson.string(json['key']) ?? '',
        name: PlatformJson.string(json['name']) ?? '',
        about: PlatformJson.string(json['about']) ?? '',
        picture: PlatformJson.string(json['picture']),
      );
}

class PlatformThemePage {
  final String slug;
  final String title;

  const PlatformThemePage({required this.slug, required this.title});
}

class PlatformThemeSectionRow {
  final int id;
  final String label;
  final bool isVisible;

  /// Shown only between two dates, which are set in the web editor.
  final bool isScheduled;
  final int cards;
  final String? picture;

  const PlatformThemeSectionRow({
    required this.id,
    required this.label,
    required this.isVisible,
    required this.isScheduled,
    required this.cards,
    this.picture,
  });

  factory PlatformThemeSectionRow.fromJson(Map<String, dynamic> json) =>
      PlatformThemeSectionRow(
        id: PlatformJson.count(json['id']),
        label: PlatformJson.string(json['label']) ?? '',
        isVisible: PlatformJson.flag(json['is_visible']),
        isScheduled: PlatformJson.flag(json['is_scheduled']),
        cards: PlatformJson.count(json['cards']),
        picture: PlatformJson.string(json['picture']),
      );
}

/// One page of a draft, with its sections in the order customers would see them.
class PlatformThemeDraft {
  final PlatformThemeStamp stamp;
  final PlatformThemeVersion? version;
  final List<PlatformThemePage> pages;
  final String page;
  final List<PlatformThemeSectionRow> sections;

  const PlatformThemeDraft({
    required this.stamp,
    required this.pages,
    required this.page,
    required this.sections,
    this.version,
  });

  factory PlatformThemeDraft.fromJson(Map<String, dynamic> json) =>
      PlatformThemeDraft(
        stamp: PlatformThemeStamp.fromJson(json),
        version: PlatformThemeVersion.orNone(json['draft']),
        pages: <PlatformThemePage>[
          for (final Map<String, dynamic> page
              in PlatformJson.maps(json['pages']))
            PlatformThemePage(
              slug: PlatformJson.string(page['slug']) ?? '',
              title: PlatformJson.string(page['title']) ?? '',
            ),
        ],
        page: PlatformJson.string(json['page']) ?? '',
        sections: PlatformJson.maps(json['sections'])
            .map(PlatformThemeSectionRow.fromJson)
            .toList(),
      );
}

/// How a field of a theme is answered. A type this app has not heard of is null, and its field is not drawn.
enum PlatformThemeFieldType {
  text,
  textarea,
  image,
  link,
  boolean,
  select,
  number,
  color;

  static PlatformThemeFieldType? parse(Object? value) {
    for (final PlatformThemeFieldType type in values) {
      if (type.name == value) return type;
    }
    return null;
  }
}

class PlatformThemeOption {
  final Object? value;
  final String label;

  const PlatformThemeOption({required this.value, required this.label});
}

/// The same words in one more language, under a key of their own.
class PlatformThemeFieldLanguage {
  final String key;
  final String locale;
  final Object? value;

  const PlatformThemeFieldLanguage(
      {required this.key, required this.locale, this.value});
}

/// One setting of a section, a card or a look, as the registry of the web editor describes it. The app holds no list of
/// components and no list of their settings: it draws what is in here.
class PlatformThemeField {
  final String key;
  final PlatformThemeFieldType type;
  final String label;
  final String? hint;
  final Object? value;
  final List<PlatformThemeOption> options;
  final num? min;
  final num? max;
  final num? step;
  final List<PlatformThemeFieldLanguage> languages;

  /// What fits a picture here, as the section is set now.
  final MediaSpecification? fits;

  const PlatformThemeField({
    required this.key,
    required this.type,
    required this.label,
    this.hint,
    this.value,
    this.options = const <PlatformThemeOption>[],
    this.min,
    this.max,
    this.step,
    this.languages = const <PlatformThemeFieldLanguage>[],
    this.fits,
  });

  static List<PlatformThemeField> listFrom(Object? value) =>
      <PlatformThemeField>[
        for (final Map<String, dynamic> json in PlatformJson.maps(value))
          if (PlatformThemeFieldType.parse(json['type'])
              case final PlatformThemeFieldType type)
            PlatformThemeField(
              key: PlatformJson.string(json['key']) ?? '',
              type: type,
              label: PlatformJson.string(json['label']) ?? '',
              hint: PlatformJson.string(json['hint']),
              value: json['value'],
              options: <PlatformThemeOption>[
                for (final Map<String, dynamic> option
                    in PlatformJson.maps(json['options']))
                  PlatformThemeOption(
                      value: option['value'],
                      label: PlatformJson.string(option['label']) ??
                          '${option['value']}'),
              ],
              min: _number(json['min']),
              max: _number(json['max']),
              step: _number(json['step']),
              languages: <PlatformThemeFieldLanguage>[
                for (final Map<String, dynamic> language
                    in PlatformJson.maps(json['languages']))
                  PlatformThemeFieldLanguage(
                    key: PlatformJson.string(language['key']) ?? '',
                    locale: PlatformJson.string(language['locale']) ?? '',
                    value: language['value'],
                  ),
              ],
              fits: MediaSpecification.orNone(json['guide']),
            ),
      ];

  static num? _number(Object? value) => value is num
      ? value
      : value is String
          ? num.tryParse(value)
          : null;
}

/// One card of a section, such as one picture of a slider.
class PlatformThemeCard {
  final int id;
  final String label;
  final String? picture;
  final bool isVisible;

  /// Its words and picture come from a banner of the shop. A change here gives the draft a card of its own and leaves the banner alone.
  final bool isDrawnFromABanner;
  final List<PlatformThemeField> fields;

  const PlatformThemeCard({
    required this.id,
    required this.label,
    required this.isVisible,
    required this.isDrawnFromABanner,
    required this.fields,
    this.picture,
  });

  factory PlatformThemeCard.fromJson(Map<String, dynamic> json) =>
      PlatformThemeCard(
        id: PlatformJson.count(json['id']),
        label: PlatformJson.string(json['label']) ?? '',
        picture: PlatformJson.string(json['picture']),
        isVisible: PlatformJson.flag(json['is_visible']),
        isDrawnFromABanner: PlatformJson.flag(json['is_drawn_from_a_banner']),
        fields: PlatformThemeField.listFrom(json['fields']),
      );
}

/// The form of one section.
class PlatformThemeSection {
  final PlatformThemeStamp stamp;
  final int id;
  final String page;
  final String label;
  final bool isVisible;

  /// How many settings of the section need the web editor and are therefore not in [fields].
  final int onlyOnTheWeb;
  final List<PlatformThemeField> fields;
  final List<PlatformThemeCard> cards;

  const PlatformThemeSection({
    required this.stamp,
    required this.id,
    required this.page,
    required this.label,
    required this.isVisible,
    required this.onlyOnTheWeb,
    required this.fields,
    required this.cards,
  });

  factory PlatformThemeSection.fromJson(Map<String, dynamic> json) =>
      PlatformThemeSection(
        stamp: PlatformThemeStamp.fromJson(json),
        id: PlatformJson.count(json['id']),
        page: PlatformJson.string(json['page']) ?? '',
        label: PlatformJson.string(json['label']) ?? '',
        isVisible: PlatformJson.flag(json['is_visible']),
        onlyOnTheWeb: PlatformJson.count(json['only_on_the_web']),
        fields: PlatformThemeField.listFrom(json['fields']),
        cards: PlatformJson.maps(json['cards'])
            .map(PlatformThemeCard.fromJson)
            .toList(),
      );
}

/// One group of the look: the colours in the light, the colours in the dark, the glass or the motion.
class PlatformThemeLookGroup {
  final String key;
  final String label;
  final List<PlatformThemeField> fields;

  const PlatformThemeLookGroup(
      {required this.key, required this.label, required this.fields});
}

class PlatformThemeLook {
  final PlatformThemeStamp stamp;
  final List<PlatformThemeLookGroup> groups;

  /// How many pairs of colours cannot be read on each other as the draft stands.
  final int unreadablePairs;

  const PlatformThemeLook(
      {required this.stamp,
      required this.groups,
      required this.unreadablePairs});

  factory PlatformThemeLook.fromJson(Map<String, dynamic> json) =>
      PlatformThemeLook(
        stamp: PlatformThemeStamp.fromJson(json),
        groups: <PlatformThemeLookGroup>[
          for (final Map<String, dynamic> group
              in PlatformJson.maps(json['groups']))
            PlatformThemeLookGroup(
              key: PlatformJson.string(group['key']) ?? '',
              label: PlatformJson.string(group['label']) ?? '',
              fields: PlatformThemeField.listFrom(group['fields']),
            ),
        ],
        unreadablePairs: PlatformJson.list(json['contrast']).length,
      );
}

class PlatformThemePicture {
  final int id;
  final String url;
  final String label;
  final int? width;
  final int? height;

  const PlatformThemePicture(
      {required this.id,
      required this.url,
      required this.label,
      this.width,
      this.height});

  factory PlatformThemePicture.fromJson(Map<String, dynamic> json) =>
      PlatformThemePicture(
        id: PlatformJson.count(json['id']),
        url: PlatformJson.string(json['url']) ?? '',
        label: PlatformJson.string(json['label']) ?? '',
        width: PlatformJson.integer(json['width']),
        height: PlatformJson.integer(json['height']),
      );
}

class PlatformThemePictures {
  final List<PlatformThemePicture> items;
  final bool hasMore;

  const PlatformThemePictures({required this.items, required this.hasMore});

  factory PlatformThemePictures.fromJson(Map<String, dynamic> json) =>
      PlatformThemePictures(
        items: PlatformJson.maps(json['items'])
            .map(PlatformThemePicture.fromJson)
            .toList(),
        hasMore: PlatformJson.flag(json['more']),
      );
}

/// A link the shop opens a draft with, which ends by itself. It is opened and never kept.
class PlatformThemePreview {
  final Uri address;

  const PlatformThemePreview({required this.address});

  static PlatformThemePreview? fromJson(Map<String, dynamic> json) {
    final Uri? address = Uri.tryParse(PlatformJson.string(json['url']) ?? '');

    return address != null &&
            (address.isScheme('https') || address.isScheme('http'))
        ? PlatformThemePreview(address: address)
        : null;
  }
}
