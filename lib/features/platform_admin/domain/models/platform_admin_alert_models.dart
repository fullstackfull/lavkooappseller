import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';

/// How serious an alert is, in the words the API uses.
abstract final class PlatformSeverity {
  static const String critical = 'critical';
  static const String warning = 'warning';
  static const String info = 'info';

  /// Worst first, which is the order a filter lists them in.
  static const List<String> all = <String>[critical, warning, info];

  /// A severity the app has never heard of ranks below the lowest it knows, so
  /// that it can never be drawn as more serious than what the API calls critical.
  static int rank(String severity) => switch (severity) {
        critical => 3,
        warning => 2,
        info => 1,
        _ => 0,
      };
}

/// The rows of a list an alert is about: the condition it raised and, for one of them, its id.
///
/// The condition is the server's own word and is sent back as it came. This app neither lists the words nor
/// translates one into another, so a condition of a later server narrows its list in this build too.
typedef PlatformListNarrowing = ({String? condition, int? id});

/// The screens an alert may lead to: its market, or one of the lists that take the condition of an alert.
enum PlatformAlertPlace {
  market(null),
  orders(PlatformCapability.orders),
  returns(PlatformCapability.returns),
  products(PlatformCapability.products),
  inventory(PlatformCapability.inventory),
  sellers(PlatformCapability.sellers);

  const PlatformAlertPlace(this.capability);

  /// The part of the API the list belongs to, by whose name a link names it. None for the market: whoever may see
  /// the alert may see the market it is of.
  final PlatformCapability? capability;

  static PlatformAlertPlace? ofList(String name) {
    for (final PlatformAlertPlace place in PlatformAlertPlace.values) {
      if (place.capability?.wireName == name) return place;
    }
    return null;
  }
}

/// Where an alert asks the app to go: a market (`markets/XX`), or the rows of one list the alert counted
/// (`products?market=XX&condition=oversold`, and `&id=7` for one of them).
///
/// It is read strictly. A list, a member or a value this app does not know makes the whole link unreadable, because
/// a list opened with a part of its link left out shows other rows than the ones the alert counted.
class PlatformDeepLink {
  final PlatformAlertPlace place;
  final String market;
  final PlatformListNarrowing narrowing;

  const PlatformDeepLink._({required this.place, required this.market, this.narrowing = (condition: null, id: null)});

  /// The market itself, which every alert can fall back on.
  PlatformDeepLink.ofMarket(String market)
      : this._(place: PlatformAlertPlace.market, market: PlatformMarketCode.normalize(market));

  /// The part of a list of [market] that a figure of the overview counts, by the name the server has for it.
  PlatformDeepLink.ofCounted({required this.place, required String market, required String condition})
      : market = PlatformMarketCode.normalize(market),
        narrowing = (condition: condition, id: null);

  static final RegExp _marketLink = RegExp(r'^markets/([A-Za-z]{2})$');
  static final RegExp _listLink = RegExp(r'^([a-z]+)\?(.+)$');
  static final RegExp _member = RegExp(r'^(market|condition|id)=([A-Za-z0-9_]+)$');
  static final RegExp _marketCode = RegExp(r'^[A-Za-z]{2}$');
  static final RegExp _conditionWord = RegExp(r'^[a-z][a-z_]*$');

  static PlatformDeepLink? parse(String? link) {
    if (link == null) return null;

    final RegExpMatch? market = _marketLink.firstMatch(link);
    if (market != null) return PlatformDeepLink.ofMarket(market.group(1)!);

    final RegExpMatch? list = _listLink.firstMatch(link);
    final PlatformAlertPlace? place = list == null ? null : PlatformAlertPlace.ofList(list.group(1)!);
    return place == null ? null : _ofList(place, _membersOf(list!.group(2)!));
  }

  static PlatformDeepLink? _ofList(PlatformAlertPlace place, Map<String, String>? members) {
    if (members == null) return null;

    final String? market = members['market'];
    final String? condition = members['condition'];
    final int? id = int.tryParse(members['id'] ?? '');
    final bool readable = market != null &&
        _marketCode.hasMatch(market) &&
        (condition == null || _conditionWord.hasMatch(condition)) &&
        (!members.containsKey('id') || (id != null && id > 0));
    if (!readable) return null;

    return PlatformDeepLink._(
      place: place,
      market: PlatformMarketCode.normalize(market),
      narrowing: (condition: condition, id: id),
    );
  }

  /// The members of a link, or null when one is not known, is named twice or is not a plain word.
  static Map<String, String>? _membersOf(String query) {
    final Map<String, String> members = <String, String>{};
    for (final String part in query.split('&')) {
      final RegExpMatch? member = _member.firstMatch(part);
      if (member == null || members.containsKey(member.group(1))) return null;
      members[member.group(1)!] = member.group(2)!;
    }
    return members;
  }
}

/// One kind of thing behind an alert, and the way to the ones it counted.
class PlatformAlertWay {
  /// `order`, `product`, `seller` or `market`, in the words the API uses.
  final String kind;
  final PlatformDeepLink? link;

  const PlatformAlertWay({required this.kind, this.link});

  factory PlatformAlertWay.fromJson(Map<String, dynamic> json) => PlatformAlertWay(
        kind: PlatformJson.string(json['kind']) ?? '',
        link: PlatformDeepLink.parse(PlatformJson.string(json['link'])),
      );
}

/// One thing the platform noticed, worked out when it was asked for.
///
/// `code` is what the app localises by. `message` is plain English for a person
/// reading a log: it is never translated and may change, so it is shown as
/// detail and never parsed.
class PlatformAlertModel {
  final String id;
  final String severity;
  final String market;
  final String code;
  final String message;

  /// How many the alert counted, or null from a server that says it in the sentence alone.
  final int? count;
  final String? deepLink;

  /// What the alert is about, kind by kind, and the way to each. Empty from a server that names none: such an alert
  /// opens its market, as every alert did before.
  final List<PlatformAlertWay> leadsTo;
  final DateTime? generatedAt;

  /// Who last recorded that they had SEEN this condition in this market, or null
  /// when nobody has (GCC-20 level 2, L2-3).
  ///
  /// It SILENCES NOTHING: an acknowledged alert is still in this list, at the
  /// severity it had. Deciding that an alert does not matter is a higher class
  /// of decision and this app cannot take it.
  final PlatformAlertAcknowledgementModel? acknowledged;

  const PlatformAlertModel({
    required this.id,
    required this.severity,
    required this.market,
    required this.code,
    required this.message,
    this.count,
    this.deepLink,
    this.leadsTo = const <PlatformAlertWay>[],
    this.generatedAt,
    this.acknowledged,
  });

  factory PlatformAlertModel.fromJson(Map<String, dynamic> json) => PlatformAlertModel(
        id: PlatformJson.string(json['id']) ?? '',
        severity: PlatformJson.string(json['severity']) ?? '',
        market: PlatformJson.string(json['market']) ?? '',
        code: PlatformJson.string(json['code']) ?? '',
        message: PlatformJson.string(json['message']) ?? '',
        count: PlatformJson.integer(json['count']),
        deepLink: PlatformJson.string(json['deep_link']),
        leadsTo: PlatformJson.maps(json['leads_to']).map(PlatformAlertWay.fromJson).toList(),
        generatedAt: PlatformJson.moment(json['generated_at']),
        acknowledged: json['acknowledged'] is Map
            ? PlatformAlertAcknowledgementModel.fromJson(PlatformJson.map(json['acknowledged']))
            : null,
      );

  PlatformDeepLink? get link => PlatformDeepLink.parse(deepLink);
}

/// One thing an alert counted, named only in the signed-in answer to `GET /alerts/{id}` and never in a push.
class PlatformAlertEntity {
  final String kind;

  /// Null for the market itself, which is named by its code.
  final int? id;
  final String market;
  final PlatformDeepLink? link;

  const PlatformAlertEntity({required this.kind, required this.market, this.id, this.link});

  factory PlatformAlertEntity.fromJson(Map<String, dynamic> json) => PlatformAlertEntity(
        kind: PlatformJson.string(json['kind']) ?? '',
        id: PlatformJson.integer(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        link: PlatformDeepLink.parse(PlatformJson.string(json['link'])),
      );
}

/// The things behind one alert, as far as this grant may open them.
class PlatformAlertEntities {
  final String alertId;
  final String alertCode;
  final String market;

  /// How many the alert counted. It can be more than there are entities: several failed events may be of one order.
  final int count;
  final List<PlatformAlertEntity> entities;
  final int page;
  final int total;
  final bool hasMore;

  /// The kinds the server held back, because the grant does not include their list.
  final List<String> withheld;

  const PlatformAlertEntities({
    required this.alertId,
    required this.alertCode,
    required this.market,
    required this.entities,
    this.count = 0,
    this.page = 1,
    this.total = 0,
    this.hasMore = false,
    this.withheld = const <String>[],
  });

  factory PlatformAlertEntities.fromJson(Map<String, dynamic> json, Map<String, dynamic> meta) => PlatformAlertEntities(
        alertId: PlatformJson.string(json['alert_id']) ?? '',
        alertCode: PlatformJson.string(json['alert_code']) ?? '',
        market: PlatformJson.string(json['market']) ?? '',
        count: PlatformJson.count(json['count']),
        entities: PlatformJson.maps(json['entities']).map(PlatformAlertEntity.fromJson).toList(),
        page: PlatformJson.integer(meta['page']) ?? 1,
        total: PlatformJson.count(meta['total']),
        hasMore: PlatformJson.flag(meta['has_more']),
        withheld: PlatformJson.strings(meta['withheld']),
      );

  /// The way to the one entity this answer holds of a list, or null when it holds none or several. Several, and a
  /// page that is not the last, are what the narrowed list is for.
  PlatformDeepLink? onlyOneOf(PlatformAlertPlace place) {
    final List<PlatformDeepLink> links = entities
        .map((PlatformAlertEntity entity) => entity.link)
        .whereType<PlatformDeepLink>()
        .where((PlatformDeepLink link) => link.place == place)
        .toList();

    return links.length == 1 && !hasMore ? links.single : null;
  }
}

/// One recorded "I have seen this", as the alert carries it.
class PlatformAlertAcknowledgementModel {
  final int id;
  final int by;
  final DateTime? at;
  final String? note;

  const PlatformAlertAcknowledgementModel({required this.id, required this.by, this.at, this.note});

  factory PlatformAlertAcknowledgementModel.fromJson(Map<String, dynamic> json) => PlatformAlertAcknowledgementModel(
        id: PlatformJson.integer(json['id']) ?? 0,
        by: PlatformJson.integer(json['by']) ?? 0,
        at: PlatformJson.moment(json['at']),
        note: PlatformJson.string(json['note']),
      );
}

/// The answer to recording one: the alert it was for, and the record itself.
class PlatformAlertAcknowledged {
  final String alertId;
  final String alertCode;
  final String market;
  final String severity;
  final PlatformAlertAcknowledgementModel acknowledged;

  const PlatformAlertAcknowledged({
    required this.alertId,
    required this.alertCode,
    required this.market,
    required this.severity,
    required this.acknowledged,
  });

  factory PlatformAlertAcknowledged.fromJson(Map<String, dynamic> json) => PlatformAlertAcknowledged(
        alertId: PlatformJson.string(json['alert_id']) ?? '',
        alertCode: PlatformJson.string(json['alert_code']) ?? '',
        market: PlatformJson.string(json['market']) ?? '',
        severity: PlatformJson.string(json['severity']) ?? '',
        acknowledged: PlatformAlertAcknowledgementModel.fromJson(PlatformJson.map(json['acknowledged'])),
      );
}

/// A page of alerts, with how it was asked for and how many there are.
class PlatformAlertPage {
  final List<PlatformAlertModel> alerts;
  final PlatformScope scope;
  final String market;
  final String? severity;
  final DateTime? generatedAt;
  final int page;
  final int perPage;
  final int total;
  final bool hasMore;

  const PlatformAlertPage({
    required this.alerts,
    required this.scope,
    required this.market,
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasMore,
    this.severity,
    this.generatedAt,
  });

  factory PlatformAlertPage.fromJson(List<Map<String, dynamic>> rows, Map<String, dynamic> meta) => PlatformAlertPage(
        alerts: rows.map(PlatformAlertModel.fromJson).toList(),
        scope: PlatformScope.parse(meta['scope']),
        market: PlatformJson.string(meta['market']) ?? PlatformMarketCode.all,
        severity: PlatformJson.string(meta['severity']),
        generatedAt: PlatformJson.moment(meta['generated_at']),
        page: PlatformJson.integer(meta['page']) ?? 1,
        perPage: PlatformJson.count(meta['per_page']),
        total: PlatformJson.count(meta['total']),
        hasMore: PlatformJson.flag(meta['has_more']),
      );
}
