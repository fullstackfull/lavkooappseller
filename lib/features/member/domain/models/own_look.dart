import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// One thing about the look of a page: one of a few answers, or a number between two others.
class OwnLookSetting {
  OwnLookSetting.fromJson(Map<String, dynamic> json)
      : key = '${json['key']}',
        name = '${json['name']}',
        value = json['value'] == null ? null : '${json['value']}',
        asTheShopHasIt = '${json['as_the_shop_has_it'] ?? ''}',
        choices = <String, String>{
          for (final Map<String, dynamic> choice
              in listOf(json['choices']).map(mapOf))
            '${choice['value']}': '${choice['name']}',
        },
        least = intOf(json['least']),
        most = intOf(json['most']),
        ofTheShop = intOf(json['of_the_shop']);

  final String key;
  final String name;

  /// Nothing where it is as the shop has it.
  final String? value;
  final String asTheShopHasIt;
  final Map<String, String> choices;
  final int? least;
  final int? most;
  final int? ofTheShop;

  bool get isNumber => least != null && most != null;

  static List<OwnLookSetting> listFromJson(Map<String, dynamic> json) =>
      <OwnLookSetting>[
        for (final Object? setting in listOf(json['settings']))
          OwnLookSetting.fromJson(mapOf(setting))
      ];
}
