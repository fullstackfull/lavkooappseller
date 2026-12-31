import 'package:syriacosmeticsmanger/features/member/domain/models/own_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// A product a member recommends, with what they say to it.
class OwnProduct {
  const OwnProduct(
      {required this.id,
      required this.name,
      required this.picture,
      this.says = '',
      this.step = '',
      this.share,
      this.beside,
      this.isBesideChanged = false});

  OwnProduct.fromJson(Map<String, dynamic> json)
      : id = intOf(json['id']) ?? 0,
        name = '${json['name'] ?? ''}',
        picture = '${json['picture'] ?? ''}',
        says = '${json['says'] ?? ''}',
        step = '${json['step'] ?? ''}',
        share = wordsOf(json['share']),
        beside = OwnBeside.fromJson(json['beside']),
        isBesideChanged = false;

  final int id;
  final String name;
  final String picture;
  final String says;

  /// When it is used, in a routine: "Morning", "After the shower".
  final String step;

  /// What the shop is asked for when it is sent to somebody; nothing while customers do not see it here.
  final String? share;

  /// The picture or film that stands beside it.
  final OwnBeside? beside;

  /// Whether [beside] was chosen or taken away here. What was not touched is not told to the server, which keeps what it has.
  final bool isBesideChanged;

  OwnProduct saying({required String says, required String step}) => OwnProduct(
      id: id,
      name: name,
      picture: picture,
      says: says,
      step: step,
      share: share,
      beside: beside,
      isBesideChanged: isBesideChanged);

  OwnProduct withBeside(OwnBeside? chosen) => OwnProduct(
      id: id,
      name: name,
      picture: picture,
      says: says,
      step: step,
      share: share,
      beside: chosen,
      isBesideChanged: true);

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'says': says,
        'step': step,
        if (isBesideChanged)
          if (beside == null)
            'without_beside': true
          else if (beside!.kind == BesideKind.link)
            'beside_link': beside!.address,
      };
}

/// A list of products on the page, in the order customers see it.
class OwnList {
  const OwnList(
      {required this.id,
      required this.kind,
      required this.heading,
      required this.isShown,
      required this.words,
      required this.products,
      this.share});

  OwnList.fromJson(Map<String, dynamic> json)
      : id = intOf(json['id']),
        kind = '${json['kind'] ?? ''}',
        heading = '${json['heading'] ?? ''}',
        isShown = flagOf(json['is_shown']) ?? false,
        share = wordsOf(json['share']),
        words = saidIn(json['words']),
        products = <OwnProduct>[
          for (final Object? product in listOf(json['products']))
            OwnProduct.fromJson(mapOf(product))
        ];

  /// Nothing for a list the server does not know yet.
  final int? id;
  final String kind;
  final String heading;
  final bool isShown;
  final Map<String, Map<String, String>> words;
  final List<OwnProduct> products;

  /// As of a product.
  final String? share;

  static const String routine = 'routine';

  /// The files of the phone that go with it, each under the place of its product.
  Map<int, String> get files => <int, String>{
        for (int at = 0; at < products.length; at++)
          if (products[at].beside?.path case final String path) at: path,
      };

  Map<String, Object?> toJson() => <String, Object?>{
        'kind': kind,
        'is_shown': isShown,
        'words': words,
        'products': <Map<String, Object?>>[
          for (final OwnProduct product in products) product.toJson()
        ],
      };
}

/// Every list of the page, and what a list may be.
class OwnGoods {
  OwnGoods.fromJson(Map<String, dynamic> json)
      : kinds = <String, String>{
          for (final Map<String, dynamic> kind
              in listOf(json['kinds']).map(mapOf))
            '${kind['value']}': '${kind['name']}',
        },
        mostInAList = intOf(json['most_in_a_list']) ?? 0,
        beside = BesideRules.fromJson(mapOf(json['beside'])),
        lists = <OwnList>[
          for (final Object? list in listOf(json['lists']))
            OwnList.fromJson(mapOf(list))
        ];

  final Map<String, String> kinds;
  final int mostInAList;
  final BesideRules beside;
  final List<OwnList> lists;
}
