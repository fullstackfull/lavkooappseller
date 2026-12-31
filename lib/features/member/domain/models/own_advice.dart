import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// Where a suggestion is carried out. One this app does not know yet is read and leads nowhere.
enum AdviceLeadsTo {
  page,
  goods,
  links,
  nowhere;

  static AdviceLeadsTo of(Object? wire) =>
      values.firstWhere((AdviceLeadsTo one) => one.name == wire,
          orElse: () => nowhere);
}

/// One suggestion, in words of the server, with the figures it rests on.
class OwnFinding {
  OwnFinding.fromJson(Map<String, dynamic> json)
      : kindName = wordsOf(json['kind_name']),
        says = '${json['says'] ?? ''}',
        about = wordsOf(json['about']),
        why = wordsOf(json['why']),
        figures = <(String, String)>[
          for (final Map<String, dynamic> figure
              in listOf(json['figures']).map(mapOf))
            ('${figure['name']}', '${figure['value']}')
        ],
        leadsTo = AdviceLeadsTo.of(json['opens']),
        button = wordsOf(json['button']),
        _listKind = wordsOf(json['list_kind']),
        products = <OwnProduct>[
          for (final Object? product in listOf(json['products']))
            OwnProduct.fromJson(mapOf(product))
        ];

  final String? kindName;
  final String says;
  final String? about;
  final String? why;

  /// What was counted, and the count as it may be told.
  final List<(String, String)> figures;
  final AdviceLeadsTo leadsTo;
  final String? button;
  final String? _listKind;
  final List<OwnProduct> products;

  /// The list it suggests, which nobody has kept yet.
  OwnList? listIn(OwnGoods goods) => products.isEmpty
      ? null
      : OwnList(
          id: null,
          kind: goods.kinds.containsKey(_listKind)
              ? _listKind!
              : goods.kinds.keys.first,
          heading: '',
          isShown: true,
          words: const <String, Map<String, String>>{},
          products: products.take(goods.mostInAList).toList());
}

/// What the orders of the last days suggest for the own page.
class OwnAdvice {
  OwnAdvice.fromJson(Map<String, dynamic> json)
      : days = intOf(json['days']) ?? 0,
        findings = <OwnFinding>[
          for (final Object? finding in listOf(json['findings']))
            OwnFinding.fromJson(mapOf(finding))
        ];

  final int days;
  final List<OwnFinding> findings;
}
