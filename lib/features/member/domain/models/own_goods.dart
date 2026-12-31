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
      this.share});

  OwnProduct.fromJson(Map<String, dynamic> json)
      : id = intOf(json['id']) ?? 0,
        name = '${json['name'] ?? ''}',
        picture = '${json['picture'] ?? ''}',
        says = '${json['says'] ?? ''}',
        step = '${json['step'] ?? ''}',
        share = wordsOf(json['share']);

  final int id;
  final String name;
  final String picture;
  final String says;

  /// When it is used, in a routine: "Morning", "After the shower".
  final String step;

  /// What the shop is asked for when it is sent to somebody; nothing while customers do not see it here.
  final String? share;

  OwnProduct saying({required String says, required String step}) => OwnProduct(
      id: id,
      name: name,
      picture: picture,
      says: says,
      step: step,
      share: share);

  Map<String, Object?> toJson() =>
      <String, Object?>{'id': id, 'says': says, 'step': step};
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
        lists = <OwnList>[
          for (final Object? list in listOf(json['lists']))
            OwnList.fromJson(mapOf(list))
        ];

  final Map<String, String> kinds;
  final int mostInAList;
  final List<OwnList> lists;
}
