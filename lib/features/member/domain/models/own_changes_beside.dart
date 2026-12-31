import 'package:syriacosmeticsmanger/features/member/domain/models/own_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// One thing as customers see it now and as it would be.
class NowAndThen {
  const NowAndThen(
      {required this.name,
      this.language,
      required this.now,
      required this.then});

  final String name;
  final String? language;
  final String? now;
  final String? then;
}

/// A product in a list that would change.
class ProductBeside {
  ProductBeside.fromJson(Map<String, dynamic> json)
      : name = '${json['name'] ?? ''}',
        picture = '${json['picture'] ?? ''}',
        isNew = flagOf(json['is_new']) ?? false,
        beside = OwnBeside.fromJson(json['beside'])?.kind,
        isBesideChanged = flagOf(json['beside_changed']) ?? false,
        says = wordsOf(json['says']);

  final String name;
  final String picture;
  final bool isNew;
  final String? says;

  /// Which of them stands beside it, and whether that is another one than now.
  final BesideKind? beside;
  final bool isBesideChanged;
}

/// A list that would be added, changed or taken away.
class ListBeside {
  ListBeside.fromJson(Map<String, dynamic> json)
      : title = '${json['title'] ?? ''}',
        state = '${json['state'] ?? ''}',
        products = <ProductBeside>[
          for (final Object? line in listOf(json['products']))
            ProductBeside.fromJson(mapOf(line))
        ],
        gone = <String>[
          for (final Object? name in listOf(json['gone'])) '$name'
        ];

  final String title;

  /// new, changed or gone.
  final String state;
  final List<ProductBeside> products;
  final List<String> gone;
}

/// Everything the shop is asked to change, beside what stands on the page now.
class OwnChangesBeside {
  OwnChangesBeside.fromJson(Map<String, dynamic> json)
      : words = <NowAndThen>[
          for (final Map<String, dynamic> line
              in listOf(json['words']).map(mapOf))
            NowAndThen(
                name: '${line['field'] ?? ''}',
                language: wordsOf(line['language']),
                now: wordsOf(line['now']),
                then: wordsOf(line['then'])),
        ],
        pictures = <NowAndThen>[
          for (final Map<String, dynamic> line
              in listOf(json['pictures']).map(mapOf))
            NowAndThen(
                name: '${line['label'] ?? ''}',
                now: wordsOf(line['now']),
                then: wordsOf(line['then'])),
        ],
        look = <NowAndThen>[
          for (final Map<String, dynamic> line
              in listOf(json['look']).map(mapOf))
            NowAndThen(
                name: '${line['name'] ?? ''}',
                now: wordsOf(line['now']),
                then: wordsOf(line['then'])),
        ],
        networks = <NowAndThen>[
          for (final Map<String, dynamic> line
              in listOf(json['networks']).map(mapOf))
            NowAndThen(
                name: '${line['name'] ?? ''}',
                now: wordsOf(line['now']),
                then: wordsOf(line['then'])),
        ],
        goods = <ListBeside>[
          for (final Object? list in listOf(json['goods']))
            ListBeside.fromJson(mapOf(list))
        ];

  final List<NowAndThen> words;
  final List<NowAndThen> pictures;
  final List<NowAndThen> look;
  final List<NowAndThen> networks;
  final List<ListBeside> goods;

  bool get isNothing =>
      words.isEmpty &&
      pictures.isEmpty &&
      look.isEmpty &&
      networks.isEmpty &&
      goods.isEmpty;
}
