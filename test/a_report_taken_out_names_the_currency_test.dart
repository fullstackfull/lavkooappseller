import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/services/vat_service_interface.dart';
import 'package:syriacosmeticsmanger/features/vat_management/screens/vat_report_screen.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

class _Taxes implements VatServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(answered(<String, Object>{
        'total_size': 2,
        'total_tax': 30,
        'total_orders': 2,
        'total_order_amount': 230,
        'limit': '10',
        'offset': '1',
        'type_wise_taxes_list': <Object>[],
        'order_transactions': <Object>[
          for (final (int id, String currency) in <(int, String)>[
            (7, 'SAR'),
            (8, 'AED')
          ])
            <String, Object>{
              'order_id': id,
              'order_amount': 115,
              'tax': 15,
              'payment_method': 'cash_on_delivery',
              'status': 'disburse',
              'created_at': '2026-12-17T21:30:00.000000Z',
              'updated_at': '2026-12-17T21:30:00.000000Z',
              'seller_is': 'seller',
              'delivered_by': 'admin',
              'transaction_id': '1',
              'delivery_charge': 0,
              'vat_amount_formats': <String, Object>{
                'total_vat_amount': 15,
                'all_vat_groups': <Object>[],
                'currency_code': currency
              },
            },
        ],
      }));
}

void main() {
  testWidgets(
      'a tax report of two markets says which money each row is in, and speaks the words of the reader',
      (WidgetTester tester) async {
    final Directory phone = Directory.systemTemp.createTempSync('a-report');
    addTearDown(() => phone.deleteSync(recursive: true));
    final TestDefaultBinaryMessenger messenger =
        tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => phone.path);
    messenger.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/share'),
        (_) async => 'shared');

    await openWithWords(tester, const VatReportScreen(),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SplashController>.value(
            value: await loadedSplashController(
              config: moneyStoreConfig(
                  currencyModel: 'single_currency',
                  symbolPosition: 'left',
                  currencies: <Map<String, dynamic>>[
                    moneyStoreCurrency(1, 'SR', 'SAR', 1)
                  ]),
              shownCurrencyCode: 'SAR',
            ),
          ),
          ChangeNotifierProvider<VatController>.value(
              value: VatController(vatServiceInterface: _Taxes())),
        ]);
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await tester.tap(find.byTooltip('تصدير كملف CSV'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump(const Duration(seconds: 6));

    final List<String> lines =
        (phone.listSync().whereType<File>().single.readAsStringSync())
            .trim()
            .split('\n');
    final String moment =
        DateConverter.isoStringToLocalString('2026-12-17T21:30:00.000000Z');
    expect(lines[0], contains(',العملة,'));
    expect(lines[0], endsWith(',الحالة'));
    expect(lines[1], '7,$moment,115.0,15.0,SAR,الدفع عند الاستلام,تم الصرف');
    expect(lines[2], contains(',AED,'));
  });
}
