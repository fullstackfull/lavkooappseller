import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/address/models/address_place_models.dart';
import 'package:syriacosmeticsmanger/features/address/repositories/address_places_repository.dart';
import 'package:syriacosmeticsmanger/features/address/widgets/places_of_an_address_widget.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/location_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/location_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/screens/edit_address_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/customer_body.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/add_new_customer_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'market_money/support/money_store.dart';

/// A shop that holds one governorate of Egypt with a hundred and twenty invented villages, and no place of Germany.
class _Shop implements AddressPlacesSource {
  /// A town of the directory of the world, which has a number of its own and none of a city.
  static const int town = 2000000007;

  bool isCut = false;
  final List<String> asked = <String>[];
  final List<(String, String, int?)> proposed = <(String, String, int?)>[];

  static const int region = 1000000001;

  static Map<String, dynamic> _city(int id) => <String, dynamic>{
        'id': id,
        'level': 'city',
        'name': 'Village $id',
        'name_ar': 'قرية $id',
        'name_en': 'Village $id',
        'path': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': region,
            'level': 'region',
            'name': 'North Sample'
          }
        ],
        'has_children': false,
        'region_id': 1,
        'city_id': id,
      };

  void _answer(String what) {
    asked.add(what);
    if (isCut) throw const SocketException('no line');
  }

  Never _refuse(int status) {
    final RequestOptions request = RequestOptions(path: '/');
    throw DioException(
        requestOptions: request,
        response:
            Response<dynamic>(requestOptions: request, statusCode: status));
  }

  @override
  Future<List<DeliveryCountry>> countries() async {
    _answer('countries');

    return DeliveryCountry.listFrom(<String, dynamic>{
      'countries': <Map<String, dynamic>>[
        <String, dynamic>{'code': 'EG', 'name': 'Egypt', 'name_en': 'Egypt'},
        <String, dynamic>{
          'code': 'DE',
          'name': 'Germany',
          'name_en': 'Germany'
        },
      ]
    });
  }

  @override
  Future<AddressFormOfACountry> form(String country) async {
    _answer('form $country');
    final String? code =
        <String, String>{'Egypt': 'EG', 'EG': 'EG', 'DE': 'DE'}[country];
    if (code == null) _refuse(422);

    return AddressFormOfACountry.fromJson(<String, dynamic>{
      'country': code,
      'levels': code == 'EG'
          ? <Map<String, dynamic>>[
              <String, dynamic>{'level': 'region', 'label': 'Governorate'},
              <String, dynamic>{'level': 'city', 'label': 'Village'},
            ]
          : const <dynamic>[],
      'has_places': code == 'EG',
      'may_propose': true,
      'fields': <String, dynamic>{
        'district': <String, dynamic>{'state': 'optional', 'label': 'District'},
        'postal_code': <String, dynamic>{
          'state': 'optional',
          'pattern': r'^\d{5}$'
        },
        'national_address': <String, dynamic>{'state': 'hidden'},
      },
    });
  }

  @override
  Future<AddressPlacePage> places(
      {required String country,
      int? parentId,
      String? level,
      String words = '',
      String? after}) async {
    _answer('places $parentId "$words" after $after');
    final List<Map<String, dynamic>> rows = parentId == null && words.isEmpty
        ? <Map<String, dynamic>>[
            <String, dynamic>{
              'id': region,
              'level': 'region',
              'name': 'North Sample',
              'region_id': 1,
              'path': const <dynamic>[],
            }
          ]
        : <Map<String, dynamic>>[
            for (int id = 1; id <= 120; id++)
              if ('Village $id'.contains(words)) _city(id)
          ];
    final int from = int.parse(after ?? '0');

    return AddressPlacePage.fromJson(<String, dynamic>{
      'places': rows.skip(from).take(30).toList(),
      'next': from + 30 < rows.length ? '${from + 30}' : null,
      'state': 'not_found',
    });
  }

  @override
  Future<AddressPlace?> place(
      {required String country, required int id}) async {
    _answer('place $id');

    return switch (id) {
      town => AddressPlace.fromJson(<String, dynamic>{
          ..._city(id),
          'region_id': null,
          'city_id': null,
        }),
      > 120 => _refuse(404),
      _ => AddressPlace.fromJson(_city(id)),
    };
  }

  @override
  Future<String?> propose(
      {required String country, required String name, int? parentId}) async {
    proposed.add((country, name, parentId));

    return null;
  }
}

class _Orders implements OrderServiceInterface {
  Map<String, Object?>? sent;

  @override
  Future<dynamic> orderAddressEdit(
      {String? orderID,
      String? addressType,
      String? contactPersonName,
      String? phone,
      String? city,
      String? zip,
      String? address,
      String? email,
      String? latitude,
      String? longitude,
      Map<String, Object>? place}) async {
    sent = <String, Object?>{'city': city, 'zip': zip, ...?place};

    return ApiResponse.withError('kept for the test');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Cart implements CartServiceInterface {
  CustomerBody? sent;

  @override
  Future<dynamic> addNewCustomer(CustomerBody customerBody) async {
    sent = customerBody;

    return ApiResponse.withError('kept for the test');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Map implements LocationServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// An address of an order and of a new customer, where the shop serves its places and where it does not.
void main() {
  late _Shop shop;
  late _Orders orders;
  late _Cart cart;

  setUp(() {
    rootBundle.clear();
    shop = _Shop();
    orders = _Orders();
    cart = _Cart();
  });

  Future<void> wait(WidgetTester tester) async {
    for (int turn = 0; turn < 10; turn++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, Widget screen,
      {bool isServed = true,
      Locale locale = const Locale('en', 'US'),
      Size size = const Size(500, 2000)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SplashController splash =
        await loadedSplashController(config: <String, dynamic>{
      ...moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, 'SR', 'SAR', 1)
          ]),
      'country_code': 'EG',
      'unified_address': <String, dynamic>{
        'mode': 'soft',
        if (isServed)
          'places': <String, dynamic>{'places_url': 'https://shop.example'},
      },
    }, shownCurrencyCode: 'SAR');

    await tester.pumpWidget(MultiProvider(
      providers: <SingleChildWidget>[
        Provider<AddressPlacesSource>.value(value: shop),
        ChangeNotifierProvider<SplashController>.value(value: splash),
        ChangeNotifierProvider<ThemeController>.value(
            value: ThemeController(
                sharedPreferences: await SharedPreferences.getInstance())),
        ChangeNotifierProvider<OrderController>.value(
            value: OrderController(orderServiceInterface: orders)),
        ChangeNotifierProvider<CartController>.value(
            value: CartController(cartServiceInterface: cart)),
        ChangeNotifierProvider<LocationController>.value(
            value: LocationController(locationServiceInterface: _Map())),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        locale: locale,
        supportedLocales: const <Locale>[
          Locale('en', 'US'),
          Locale('ar', 'SA')
        ],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalization.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: screen,
      ),
    ));
    for (int turn = 0;
        turn < 50 && find.byType(TextField).evaluate().isEmpty;
        turn++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await wait(tester);
  }

  EditAddressScreen order(
          {String? country = 'Egypt',
          int? cityId = 101,
          String city = 'Village 101'}) =>
      EditAddressScreen(
          orderId: '7',
          address: 'Sample Street 4',
          name: 'Huda Example',
          number: '+201000000001',
          zip: '',
          city: city,
          country: country,
          placeId: cityId);

  Future<void> press(WidgetTester tester, String words) async {
    await tester.ensureVisible(find.text(words).last);
    await tester.tap(find.text(words).last, warnIfMissed: false);
    await wait(tester);
  }

  testWidgets(
      'an order opens on its place by its number, and is kept with the place',
      (WidgetTester tester) async {
    await open(tester, order());

    expect(find.text('North Sample'), findsOneWidget);
    expect(shop.asked.where((String question) => question.startsWith('places')),
        isEmpty);
    await press(tester, 'Save the address');

    expect(orders.sent, <String, Object?>{
      'city': 'Village 101',
      'zip': '',
      'country': 'Egypt',
      'region_id': 1,
      'city_id': 101,
      'place_id': 101,
    });
  });

  testWidgets(
      'an order to a town of the directory opens on it and keeps it as no city',
      (WidgetTester tester) async {
    await open(tester, order(cityId: _Shop.town, city: 'Village 2000000007'));
    expect(find.text('Village 2000000007'), findsWidgets);
    await press(tester, 'Save the address');

    expect(orders.sent!['place_id'], _Shop.town);
    expect(orders.sent!.keys, isNot(contains('city_id')));
    expect(
        BillingAddressData.fromJson(const <String, dynamic>{
          'city_id': null,
          'geo_place_id': _Shop.town
        }).geoPlaceId,
        _Shop.town);
  });

  testWidgets(
      'an order whose country is not read asks for it and keeps nothing until then',
      (WidgetTester tester) async {
    await open(
        tester, order(country: 'somewhere', cityId: null, city: 'Old City'));
    await press(tester, 'Save the address');

    expect(orders.sent, isNull);
    expect(find.text('Country is required'), findsOneWidget);
  });

  testWidgets('a cut line keeps the address from being saved without its place',
      (WidgetTester tester) async {
    shop.isCut = true;
    await open(tester, order());
    await press(tester, 'Save the address');

    expect(orders.sent, isNull);
    shop.isCut = false;
    await press(tester, 'Retry');
    expect(find.text('North Sample'), findsOneWidget);
  });

  testWidgets('the hundred and first village is reached by going on',
      (WidgetTester tester) async {
    await open(tester, order(cityId: 5, city: 'Village 5'));
    await press(tester, 'Village 5');
    for (int page = 0; page < 3; page++) {
      await press(tester, 'See more');
    }
    await press(tester, 'Village 101');
    await press(tester, 'Save the address');

    expect(orders.sent!['city_id'], 101);
    expect(shop.asked, contains('places ${_Shop.region} "" after 90'));
  });

  testWidgets(
      'a new customer without a postcode is written down with their place',
      (WidgetTester tester) async {
    await open(tester, const AddNewCustomerScreen());
    final List<String> who = <String>[
      'Huda',
      'Example',
      '1000000001',
      'huda@example.test'
    ];
    for (final (int at, String words) in who.indexed) {
      await tester.enterText(find.byType(TextField).at(at), words);
    }
    await tester.enterText(find.byType(TextField).last, 'Sample Street 4');
    await press(tester, 'A name in Arabic or English');
    await tester.enterText(find.byType(TextField).last, '101');
    await wait(tester);
    await press(tester, 'Village 101');
    await press(tester, 'Add the customer');

    final CustomerBody sent = cart.sent!;
    expect(
        (sent.country, sent.city, sent.zipCode), ('Egypt', 'Village 101', ''));
    expect(sent.place,
        <String, Object>{
      'country': 'Egypt',
      'region_id': 1,
      'city_id': 101,
      'place_id': 101,
    });
  });

  testWidgets('a country without lists is written by hand',
      (WidgetTester tester) async {
    await open(tester, order());
    await press(tester, 'Egypt');
    await press(tester, 'Germany');

    expect(find.text('Village'), findsNothing);
    await press(tester, 'Save the address');
    expect(orders.sent, isNull);
    expect(find.text('City is required'), findsOneWidget);
  });

  testWidgets(
      'where the shop serves no places both pages are as they were and ask nothing',
      (WidgetTester tester) async {
    await open(tester, order(), isServed: false);
    expect(find.byType(PlacesOfAnAddressWidget), findsNothing);
    await press(tester, 'Save the address');
    expect(orders.sent, <String, Object?>{'city': 'Village 101', 'zip': ''});

    await open(tester, const AddNewCustomerScreen(), isServed: false);
    expect(find.byType(PlacesOfAnAddressWidget), findsNothing);
    expect(find.byType(TextField), findsNWidgets(8));
    expect(shop.asked, isEmpty);
  });

  testWidgets('large letters on a small phone in Arabic',
      (WidgetTester tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, order(),
        locale: const Locale('ar', 'SA'), size: const Size(320, 640));
    expect(tester.takeException(), isNull);
  });
}
