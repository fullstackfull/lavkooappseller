import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product_details/domain/services/product_details_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/waiting_change_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/waiting_agreement.dart';

import '../flows/support/scripted_adapter.dart';
import '../support/a_page_with_words.dart';
import 'the_form_of_a_product.dart';

Map<String, dynamic> _onSale({String state = 'waiting', String? reason}) =>
    <String, dynamic>{
      'id': 12,
      'name': 'Clay mask',
      'unit': 'pc',
      'code': 'CLAY12',
      'product_type': 'physical',
      'unit_price': 30,
      'current_stock': 5,
      'request_status': 1,
      'status': 1,
      'thumbnail': 'old.webp',
      'brand_id': 1,
      'category_ids': <Map<String, dynamic>>[
        <String, dynamic>{'id': '1', 'position': 1},
      ],
      'waiting_change': <String, dynamic>{
        'id': 77,
        'state': state,
        'said': 'الاسم، الصور',
        'reason': reason,
        'values': <String, dynamic>{
          'name': 'Green clay mask',
          'thumbnail': 'new.webp',
          'category_id': 2,
          'sub_category_id': 3,
        },
      },
    };

void main() {
  test('the product on sale and the product as it was asked for are told apart',
      () {
    final Product product = Product.fromJson(_onSale());
    final Product asked = product.waitingChange!.product;

    expect(product.name, 'Clay mask');
    expect(asked.name, 'Green clay mask');
    expect(asked.thumbnail, 'new.webp');
    expect(asked.categoryIds!.map((CategoryIds one) => one.id),
        <String>['2', '3']);
    expect(asked.brandId, 1, reason: 'what was not changed stays');
    expect(asked.unitPrice, 30);
  });

  test('a server that says nothing of a change or of the terms opens as before',
      () {
    expect(Product.fromJson(_onSale()..remove('waiting_change')).waitingChange,
        isNull);
    expect(WaitingAgreement.of(null), isNull);
  });

  for (final (String state, Object? mark) in <(String, Object?)>[
    ('waiting', 77),
    ('refused', null),
  ]) {
    testWidgets('a form over a change that is $state sends $mark with it',
        (WidgetTester tester) async {
      final FormOfAProduct it = await FormOfAProduct.open(tester,
          product: Product.fromJson(_onSale(state: state)),
          page: (_) => const Scaffold(),
          categories: <Map<String, Object?>>[
            for (final int id in <int>[1, 2])
              <String, Object?>{
                'id': id,
                'name': 'Category $id',
                'childes': <Object?>[
                  <String, Object?>{
                    'id': id + 1,
                    'name': 'Beneath',
                    'childes': <Object?>[]
                  },
                ],
              },
          ],
          answers: (RecordedRequest request) =>
              request.path.contains('/products/edit/')
                  ? ScriptedAnswer.json(_onSale(state: state))
                  : theUsualAnswer(request));

      expect(it.draft.original!.thumbnail,
          state == 'waiting' ? 'new.webp' : 'old.webp');
      expect(
          it.server.requests
              .where((RecordedRequest request) =>
                  request.path.contains('/products/edit/') ||
                  request.path.contains('get-product-images'))
              .map((RecordedRequest request) => request.query['as']),
          everyElement('asked'));

      final Map<String, Object?> sent = await it.save(tester);
      expect(sent['waiting_change'], mark);
      expect('${sent['category_id']}', state == 'waiting' ? '2' : '1');
    });
  }

  testWidgets('the page of the product says what waits and takes it back',
      (WidgetTester tester) async {
    final _Server server = _Server();
    final ProductDetailsController details =
        ProductDetailsController(productDetailsServiceInterface: server);
    await openWithWords(
        tester,
        Scaffold(
            body: WaitingChangeWidget(
                productId: 12,
                change: Product.fromJson(_onSale()).waitingChange!)),
        providers: <ChangeNotifierProvider<ChangeNotifier>>[
          ChangeNotifierProvider<ProductDetailsController>.value(
              value: details),
        ]);

    expect(find.text('الاسم، الصور'), findsOneWidget);
    await tester.tap(find.text('التراجع عن التعديل'));
    await tester.pump();
    expect(server.takenBack, 12);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a refusal is shown with its reason',
      (WidgetTester tester) async {
    await openWithWords(
        tester,
        Scaffold(
            body: WaitingChangeWidget(
                productId: 12,
                change: Product.fromJson(
                        _onSale(state: 'refused', reason: 'اذكر الشركة'))
                    .waitingChange!)));

    expect(find.text('اذكر الشركة'), findsOneWidget);
    expect(find.text('التراجع عن التعديل'), findsNothing);
  });
}

class _Server implements ProductDetailsServiceInterface {
  int? takenBack;

  @override
  Future<dynamic> takeBackTheChange(int? productId) async {
    takenBack = productId;

    return answered(<String, Object?>{'message': 'ok'});
  }

  @override
  Future<dynamic> getProductDetails(int? productId) async =>
      answered(_onSale()..remove('waiting_change'));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
