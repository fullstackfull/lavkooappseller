import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_calendar_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/vacation_mode_setup_screen.dart';

class _Shop implements ShopServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late ShopController shop;

  Future<void> open(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(ChangeNotifierProvider<ShopController>.value(
      value: shop,
      child: MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()),
    ));
    navigatorKey.currentState!
        .push(MaterialPageRoute<void>(builder: (_) => page));
    await tester.pumpAndSettle();
  }

  setUpAll(initializeDateFormatting);

  setUp(() {
    shop = ShopController(shopServiceInterface: _Shop())
      ..setVacationData(ShopModel(
        vacationStatus: true,
        vacationDurationType: 'custom',
        vacationStartDate: '2020-01-05 10:00:00',
        vacationEndDate: '2020-01-09 10:00:00',
        vacationNote: 'Back soon',
      ));
  });

  testWidgets(
      'the message to the customers is there when the page is opened again',
      (WidgetTester tester) async {
    await open(tester, const VacationModeScreen());
    expect(find.text('Back soon'), findsOneWidget);
  });

  testWidgets('the calendar opens for a vacation that is over',
      (WidgetTester tester) async {
    await open(
        tester,
        Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => shop.selectDateTime('start', false, context,
                dateTime:
                    DateTime.parse(shop.vacationModel!.vacationStartDate!)),
            child: const Text('open'),
          ),
        ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(LavkooCalendarWidget), findsOneWidget);
  });
}
