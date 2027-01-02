import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/controllers/shared_card_controller.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/domain/repositories/shared_card_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/screens/shared_cards_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';

import 'support/a_page_with_words.dart';

class _Splash extends Fake with ChangeNotifier implements SplashController {
  @override
  ConfigModel get configModel =>
      ConfigModel(colors: <ColorList>[], unit: <String>[]);

  @override
  CurrencyList get myCurrency =>
      CurrencyList(code: 'IQD', symbol: 'IQD', exchangeRate: 1);

  @override
  CurrencyList get usdCurrency =>
      CurrencyList(code: 'USD', symbol: r'$', exchangeRate: 1);
}

Map<String, Object?> _product(int id, String name) => <String, Object?>{
      'id': id,
      'name': name,
      'barcode': '628100000000$id',
      'brand': '',
      'thumbnail_full_url': null,
    };

class _Platform implements SharedCardRepositoryInterface {
  final List<String> done = <String>[];
  String? refuses;
  bool isLeft = false;

  @override
  Future<ApiResponse> getOffers(int page) async => answered(<String, Object?>{
        'is_on': true,
        'total_size': isLeft ? 0 : 1,
        'order': <String>['price', 'rating', 'age', 'something newer'],
        'offers': <Object>[
          if (!isLeft)
            <String, Object?>{
              'id': 4,
              'card': <String, Object?>{'id': 1, 'name': 'مصباح'},
              'product': _product(1, 'مصباح'),
              'price': 50,
              'delivery': 10,
              'sellers': 3,
              'place': 2,
              'why': 'price',
            },
        ],
      });

  @override
  Future<ApiResponse> getRequests(int page) async => answered(<String, Object?>{
        'total_size': 2,
        'requests': <Object>[
          <String, Object?>{
            'id': 8,
            'status': 'waiting',
            'reason': '',
            'product': _product(1, 'مصباح'),
            'with_product': _product(2, 'مصباح مكتب'),
          },
          <String, Object?>{
            'id': 7,
            'status': 'refused',
            'reason': 'الحجم مختلف',
            'product': _product(3, 'شمعة'),
            'with_product': null,
          },
        ],
      });

  @override
  Future<ApiResponse> find(String words, {int? forProduct}) async {
    done.add('find $words $forProduct');

    return answered(<String, Object?>{
      'products': <Object>[
        if (words != 'x')
          forProduct == null ? _product(1, 'مصباح') : _product(2, 'مصباح مكتب')
      ]
    });
  }

  @override
  Future<ApiResponse> ask(int productId, int withProductId) async {
    if (refuses != null) return ApiResponse.withError(refuses);
    done.add('ask $productId $withProductId');

    return answered(<String, Object?>{'message': 'ok'});
  }

  @override
  Future<ApiResponse> withdraw(int requestId) async {
    done.add('withdraw $requestId');

    return answered(<String, Object?>{'message': 'ok'});
  }

  @override
  Future<ApiResponse> leave(int offerId) async {
    done.add('leave $offerId');
    isLeft = true;

    return answered(<String, Object?>{'message': 'ok'});
  }
}

void main() {
  late _Platform platform;

  Future<void> open(WidgetTester tester) async {
    platform = _Platform();
    await openWithWords(tester, const SharedCardsScreen(),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SplashController>(create: (_) => _Splash()),
          ChangeNotifierProvider<SharedCardController>(
              create: (_) => SharedCardController(repository: platform)),
        ]);
    await tester.pumpAndSettle();
  }

  testWidgets('a seller reads where the offer stands and why, and may leave',
      (WidgetTester tester) async {
    await open(tester);
    expect(find.text('الترتيب 2 من 3'), findsOneWidget);
    expect(find.text('عند غيرك سعر أقل مع التوصيل'), findsOneWidget);
    expect(find.textContaining('4. العرض الأقدم'), findsOneWidget);

    await tester.tap(find.text('افصل منتجي'));
    await tester.pumpAndSettle();
    expect(platform.done, isEmpty, reason: 'it is asked first');
    await tester.tap(find.text('افصل منتجي').last);
    await tester.pumpAndSettle();
    expect(platform.done, <String>['leave 4']);
    expect(find.text('لا منتج لك مدموج مع غيره بعد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'what was asked for is read with its reason, and taken back while it waits',
      (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('طلباتك'));
    await tester.pumpAndSettle();
    expect(find.text('بانتظار القرار'), findsOneWidget);
    expect(find.textContaining('الحجم مختلف'), findsOneWidget);
    expect(find.textContaining('المنتج لم يعد موجودًا'), findsOneWidget);

    await tester.tap(find.text('سحب الطلب'));
    await tester.pumpAndSettle();
    expect(platform.done, <String>['withdraw 8']);
  });

  testWidgets('a seller says which product is the same, and reads a refusal',
      (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('أبيع هذا المنتج أيضًا'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مصباح').last);
    await tester.pumpAndSettle();
    expect(platform.done.last, 'find  1');

    await tester.tap(find.text('هو نفسه'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(platform.done.last, 'find  1', reason: 'nothing is chosen yet');

    await tester.tap(find.text('مصباح مكتب'));
    await tester.pumpAndSettle();
    platform.refuses = 'they_share_a_card';
    await tester.tap(find.text('هو نفسه'));
    await tester.pumpAndSettle();
    expect(find.text('they_share_a_card'), findsOneWidget);

    platform.refuses = null;
    await tester.tap(find.text('هو نفسه'));
    await tester.pumpAndSettle();
    expect(platform.done.last, 'ask 1 2');
    expect(find.text('بانتظار القرار'), findsOneWidget,
        reason: 'the requests are shown next');
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 6));
  });

  test('a platform that says nothing of the cards does not offer them', () {
    expect(ConfigModel().offers('product_cards'), isFalse);
  });
}
