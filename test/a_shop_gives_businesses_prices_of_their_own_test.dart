import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/services/splash_service_interface.dart';
import 'package:syriacosmeticsmanger/features/wholesale/controllers/wholesale_controller.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/repositories/wholesale_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/wholesale/screens/wholesale_screen.dart';

import 'support/a_page_with_words.dart';

const Map<String, Object?> _cream = <String, Object?>{
  'id': 9,
  'name': 'كريم',
  'currency': 'SAR',
  'public_price': 100,
  'thumbnail_full_url': null,
};

class _Platform implements WholesaleRepositoryInterface {
  _Platform({this.hasGroups = true, this.refusal});

  final bool hasGroups;
  final String? refusal;
  final List<Map<String, Object>> written = <Map<String, Object>>[];
  final List<(int, int)> takenAway = <(int, int)>[];
  final List<int> opened = <int>[];

  @override
  Future<ApiResponse> getGroups() async => answered(<String, Object>{
        'groups': <Object>[
          if (hasGroups) ...<Object>[
            <String, Object>{'id': 1, 'name': 'صيدليات', 'prices': 2},
            <String, Object>{'id': 2, 'name': 'صالونات', 'prices': 0},
          ]
        ]
      });

  @override
  Future<ApiResponse> getProducts(int group, {required int page}) async {
    opened.add(group);
    return answered(<String, Object>{
      'last_page': 1,
      'products': <Object>[
        if (group == 1 && takenAway.isEmpty)
          <String, Object?>{
            ..._cream,
            'prices': <Object>[
              _step(4, 1, 80),
              _step(5, 10, 60, isBelowCost: true)
            ],
          }
      ]
    });
  }

  static Map<String, Object> _step(int id, int from, double price,
          {bool isBelowCost = false}) =>
      <String, Object>{
        'id': id,
        'variant': '',
        'from_quantity': from,
        'price': price,
        'public_price': 100,
        'is_below_cost': isBelowCost,
        'is_no_lower': false,
      };

  @override
  Future<ApiResponse> findGoods(String words) async =>
      answered(<String, Object>{
        'goods': <Object>[
          <String, Object?>{
            ..._cream,
            'kinds': <String>['30ml', '50ml']
          }
        ]
      });

  @override
  Future<ApiResponse> write(int group,
      {required int product,
      required String variant,
      required int from,
      required double price}) async {
    if (refusal != null) return ApiResponse.withError(refusal);
    written.add(<String, Object>{
      'group': group,
      'product': product,
      'variant': variant,
      'from': from,
      'price': price
    });

    return answered(<String, Object>{'message': 'كُتب', 'id': 7});
  }

  @override
  Future<ApiResponse> takeAway(int group, int price) async {
    takenAway.add((group, price));

    return answered(<String, Object>{'message': 'أُزيل'});
  }
}

class _Splash implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  Future<void> open(WidgetTester tester, _Platform platform,
      {bool mayWrite = true}) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openWithWords(tester, WholesaleScreen(mayWrite: mayWrite),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SplashController>(
              create: (_) => SplashController(serviceInterface: _Splash())),
          ChangeNotifierProvider<WholesaleController>(
              create: (_) => WholesaleController(repository: platform)),
        ]);
    await tester.pumpAndSettle();
  }

  testWidgets('the stairs of a product say what is odd about them',
      (WidgetTester tester) async {
    await open(tester, _Platform());

    expect(find.textContaining('كريم'), findsOneWidget);
    expect(find.textContaining('10 قطع'), findsOneWidget);
    expect(find.text('أقل من تكلفته'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a price is written for one kind of a product that was found',
      (WidgetTester tester) async {
    final _Platform platform = _Platform();
    await open(tester, platform);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'كريم');
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('كريم').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('كل الأنواع'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('50ml').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '10');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect(platform.written, isEmpty, reason: 'no price was typed yet');
    expect(find.text('اكتب سعر القطعة الواحدة'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '72.5');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    expect(platform.written, <Map<String, Object>>[
      <String, Object>{
        'group': 1,
        'product': 9,
        'variant': '50ml',
        'from': 10,
        'price': 72.5
      }
    ]);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a price the platform refuses stays on the sheet with its reason',
      (WidgetTester tester) async {
    await open(tester, _Platform(refusal: 'السعر أعلى من المسموح'));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'كريم');
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('كريم').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '99');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();

    expect(find.text('السعر أعلى من المسموح'), findsOneWidget);
    expect(find.text('99'), findsOneWidget);
  });

  testWidgets('a price goes only after a yes', (WidgetTester tester) async {
    final _Platform platform = _Platform();
    await open(tester, platform);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).last);
    await tester.pumpAndSettle();
    expect(platform.takenAway, isEmpty);

    await tester.tap(find.text('أزل هذا السعر'));
    await tester.pumpAndSettle();
    expect(platform.takenAway, <(int, int)>[(1, 5)]);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('who may only read finds no way to change a price',
      (WidgetTester tester) async {
    await open(tester, _Platform(), mayWrite: false);

    expect(find.textContaining('كريم'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
  });

  testWidgets('another group is opened with its own prices',
      (WidgetTester tester) async {
    final _Platform platform = _Platform();
    await open(tester, platform);
    await tester.tap(find.textContaining('صالونات'));
    await tester.pumpAndSettle();
    expect(platform.opened, <int>[1, 2]);
    expect(find.textContaining('كريم'), findsNothing);
    expect(find.text('لا توجد أسعار خاصة بعد'), findsOneWidget);
  });

  testWidgets('where there is no group no price can be written',
      (WidgetTester tester) async {
    await open(tester, _Platform(hasGroups: false));
    expect(find.text('لا توجد مجموعات بعد'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('a platform that does not know of it offers nothing', () {
    expect(ConfigModel().offers('sellers_have_wholesale_prices'), isFalse);
  });
}
