import 'package:syriacosmeticsmanger/features/member/domain/models/own_networks.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// Where the changes of a member are on their way to the customers.
enum OwnChangesAt {
  nowhere(null),
  draft('draft'),
  waiting('waiting'),
  sentBack('sent_back'),
  approved('approved');

  const OwnChangesAt(this.wire);

  final String? wire;

  static OwnChangesAt of(Object? wire) => values
      .firstWhere((OwnChangesAt at) => at.wire == wire, orElse: () => nowhere);
}

/// What has been written, whether it is with the shop, and what the shop said to it.
class OwnChanges {
  OwnChanges.fromJson(Map<String, dynamic> json)
      : at = OwnChangesAt.of(json['state']),
        reason = wordsOf(json['reason']),
        sentOn = dayOf(json['sent_on']),
        decidedOn = dayOf(json['decided_on']),
        isLocked = flagOf(json['is_locked']) ?? false,
        written = <String>[
          for (final Object? part in listOf(json['written'])) '$part'
        ];

  final OwnChangesAt at;
  final String? reason;
  final DateTime? sentOn;
  final DateTime? decidedOn;

  /// While the shop is deciding nothing may be written.
  final bool isLocked;

  /// The parts of the page that would change, in words of the server.
  final List<String> written;

  bool get canBeSent =>
      written.isNotEmpty &&
      (at == OwnChangesAt.draft || at == OwnChangesAt.sentBack);
}

/// Which parts of the app are there for this member. What the shop has not switched on is not shown at all.
class OwnParts {
  OwnParts.fromJson(Map<String, dynamic> json)
      : words = flagOf(json['words']) ?? false,
        pictures = flagOf(json['pictures']) ?? false,
        look = flagOf(json['look']) ?? false,
        goods = flagOf(json['goods']) ?? false,
        links = flagOf(json['links']) ?? false,
        newLinks = flagOf(json['new_links']) ?? false,
        earnings = flagOf(json['earnings']) ?? false,
        advice = flagOf(json['advice']) ?? false;

  final bool words;
  final bool pictures;
  final bool look;
  final bool goods;
  final bool links;
  final bool newLinks;
  final bool earnings;
  final bool advice;
}

/// One language a page is written in.
class OwnLanguage {
  OwnLanguage.fromJson(Map<String, dynamic> json)
      : code = '${json['code']}',
        name = '${json['name']}',
        _language = '${json['language']}';

  /// The name the server keeps the words under.
  final String code;
  final String name;
  final String _language;

  bool get isWrittenFromTheRight =>
      const <String>{'ar', 'he', 'fa', 'ur', 'ku', 'ckb'}.contains(_language);
}

/// The page as customers see it, and what its owner has written for it.
class OwnPage {
  OwnPage.fromJson(Map<String, dynamic> json)
      : this._(json, mapOf(json['page']));

  OwnPage._(Map<String, dynamic> json, Map<String, dynamic> page)
      : name = wordsOf(page['name']) ?? '',
        headline = wordsOf(page['headline']),
        about = wordsOf(page['about']),
        typeName = wordsOf(page['type_name']),
        avatar = wordsOf(page['avatar']),
        cover = wordsOf(page['cover']),
        isVerified = flagOf(page['is_verified']) ?? false,
        address = wordsOf(page['address']),
        isShown = flagOf(page['is_shown']) ?? false,
        share = wordsOf(page['share']),
        standing = wordsOf(page['standing']),
        changes = OwnChanges.fromJson(mapOf(json['changes'])),
        parts = OwnParts.fromJson(mapOf(json['parts'])),
        languages = <OwnLanguage>[
          for (final Object? language in listOf(json['languages']))
            OwnLanguage.fromJson(mapOf(language))
        ],
        words = saidIn(json['words']),
        isNameNeeded = flagOf(json['name_is_needed']) ?? false,
        writtenAvatar = wordsOf(mapOf(json['pictures'])['avatar']),
        writtenCover = wordsOf(mapOf(json['pictures'])['cover']),
        networks = json['networks'] is Map
            ? OwnNetworks.fromJson(mapOf(json['networks']))
            : null,
        mostMegabytes = doubleOf(json['picture_most_mb']);

  final String name;
  final String? headline;
  final String? about;
  final String? typeName;
  final String? avatar;
  final String? cover;
  final bool isVerified;
  final String? address;

  /// Whether customers can open it now.
  final bool isShown;

  /// What the shop is asked for when the page is sent to somebody.
  final String? share;
  final String? standing;

  final OwnChanges changes;
  final OwnParts parts;
  final List<OwnLanguage> languages;

  /// What stands in the fields: language => field => words.
  final Map<String, Map<String, String>> words;
  final bool isNameNeeded;
  final String? writtenAvatar;
  final String? writtenCover;

  /// Nothing where the shop has them off, or where they are not this member's to write.
  final OwnNetworks? networks;
  final double? mostMegabytes;
}

Map<String, dynamic> mapOf(Object? json) =>
    json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{};

List<Object?> listOf(Object? json) => json is List ? json : const <Object?>[];

/// Words, or nothing where the server sent none.
String? wordsOf(Object? json) {
  final String words = json is String ? json.trim() : '';

  return words.isEmpty ? null : words;
}

DateTime? dayOf(Object? json) =>
    json is String ? DateTime.tryParse(json) : null;

/// Words of several languages: language => field => words, with an empty text where nothing was written.
Map<String, Map<String, String>> saidIn(Object? json) =>
    <String, Map<String, String>>{
      for (final MapEntry<String, dynamic> language in mapOf(json).entries)
        language.key: <String, String>{
          for (final MapEntry<String, dynamic> field
              in mapOf(language.value).entries)
            field.key: '${field.value ?? ''}',
        },
    };
