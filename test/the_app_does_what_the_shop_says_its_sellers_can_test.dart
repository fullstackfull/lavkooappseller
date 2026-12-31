import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/capabilities.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';

/// The shop says in one block what its sellers can do. What it does not say there, the app takes from the settings it always read.
void main() {
  ConfigModel shop({Object? block, String old = '1'}) => ConfigModel()
    ..capabilities = Capabilities.fromConfig(<String, dynamic>{
      if (block != null) 'capabilities': block,
    })
    ..reviewReplyStatus = old == '1'
    ..canVendorEditOrder = int.parse(old);

  Map<String, dynamic> block(Object? version, bool isOn) => <String, dynamic>{
        'version': version,
        'customers': <String, dynamic>{'seller_answers_reviews': !isOn},
        'sellers': <String, dynamic>{
          'seller_answers_reviews': isOn,
          'seller_changes_orders': isOn,
          'seller_registration': isOn,
          'seller_till': isOn,
        },
      };

  test('the block has the last word, in both directions', () {
    for (final bool isOn in <bool>[true, false]) {
      final ConfigModel config =
          shop(block: block(1, isOn), old: isOn ? '0' : '1');

      expect(config.mayAnswerReviews, isOn);
      expect(config.mayChangeOrders, isOn);
      expect(config.mayOpenAShop, isOn);
      expect(config.hasTheTill, isOn);
    }
  });

  for (final (String what, Object? said) in <(String, Object?)>[
    ('no block', null),
    ('a block of a later shape', block(Capabilities.understood + 1, false)),
    ('a block without a version', block(null, false)),
    ('a list', const <dynamic>[]),
  ]) {
    test('with $what the settings stand', () {
      expect(shop(block: said).mayAnswerReviews, isTrue);
      expect(shop(block: said, old: '0').mayAnswerReviews, isFalse);
      expect(shop(block: said).mayChangeOrders, isTrue);
      expect(shop(block: said).mayOpenAShop, isFalse);
    });
  }

  test('one that the block leaves out goes by its setting', () {
    final ConfigModel config =
        ConfigModel(sellerRegistration: '1', posActive: 1)
          ..capabilities = Capabilities.fromConfig(<String, dynamic>{
            'capabilities': <String, dynamic>{
              'version': 1,
              'sellers': <String, dynamic>{'seller_till': false},
            },
          });

    expect(config.mayOpenAShop, isTrue);
    expect(config.hasTheTill, isFalse);
  });
}
