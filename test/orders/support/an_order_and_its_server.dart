import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/services/delivery_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_setup_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/services/order_details_service_interface.dart';

import '../../support/a_page_of_the_shop.dart';
import '../../support/a_page_with_words.dart';

/// An order as the list and the page of the orders write it, with what a test wants otherwise.
Order anOrder([Map<String, Object?> otherwise = const <String, Object?>{}]) =>
    Order.fromJson(anOrderAsWritten(otherwise));

Map<String, dynamic> anOrderAsWritten(
        [Map<String, Object?> otherwise = const <String, Object?>{}]) =>
    <String, dynamic>{
      'id': 102999,
      'order_status': 'pending',
      'payment_status': 'unpaid',
      'payment_method': 'cash_on_delivery',
      'order_amount': 128.5,
      'order_type': 'default_type',
      'currency_code': 'SAR',
      'shipping_responsibility': 'sellerwise_shipping',
      'created_at': '2026-12-20T09:15:00.000000Z',
      'customer': <String, Object?>{
        'id': 7,
        'f_name': 'Reem',
        'l_name': 'Al-Harbi',
        'phone': '+966500000000',
        'email': 'reem@example.test',
      },
      ...otherwise,
    };

/// The answers of the server about orders, and what it was asked.
class OrderServer
    implements
        OrderServiceInterface,
        OrderDetailsServiceInterface,
        DeliveryServiceInterface {
  final List<Map<String, dynamic>> changes = <Map<String, dynamic>>[];
  final List<(int, String)> pagesAsked = <(int, String)>[];

  /// What the next change is answered with, and what each page of the list is.
  ApiResponse toAChange = answered(<String, Object>{'success': 1});
  ApiResponse Function(int page) toAPage = pageOfNothing;

  static ApiResponse pageOfNothing(int page) => answered(<String, Object>{
        'total_size': 0,
        'limit': 10,
        'offset': page,
        'orders': <Object>[],
      });

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final List<Object?> told = invocation.positionalArguments;
    switch (invocation.memberName) {
      case #getOrderList:
        pagesAsked.add((told[0]! as int, '${told[1]}'));
        return Future<ApiResponse>.value(toAPage(told[0]! as int));
      case #setUpOrder:
        changes.add((told.first! as OrderSetupModel).toJson()
          ..removeWhere((_, dynamic value) => value == null));
        return Future<ApiResponse>.value(toAChange);
      case #getDeliveryManList:
        return Future<ApiResponse>.value(answered(<Object>[
          for (final (int id, String name) in <(int, String)>[
            (11, 'Badr'),
            (12, 'Omar')
          ])
            <String, Object>{
              'id': id,
              'seller_id': 3,
              'f_name': name,
              'l_name': 'Salem',
              'phone': '500000000',
              'email': '$name@example.test',
              'image': '',
            },
        ]));
      case #getOrderBreakdown || #getShipmentHolds || #getParcels:
        return Future<ApiResponse>.value(answered(<String, Object>{}));
      case #getOrderDetails:
        return Future<ApiResponse>.value(answered(<Object>[
          <String, Object?>{
            'id': 1,
            'order_id': 102999,
            'qty': 1,
            'price': 128.5,
            'tax': 0,
            'discount': 0,
            'refund_request': 0,
            'order': anOrderAsWritten(),
          },
        ]));
      case #getOrderStatusList:
        return Future<ApiResponse>.value(answered(statuses));
    }
    throw UnimplementedError('${invocation.memberName}');
  }

  static const List<String> statuses = <String>[
    'pending',
    'confirmed',
    'processing',
    'out_for_delivery',
    'delivered',
    'returned',
    'failed',
    'canceled',
  ];
}

/// The controllers that a part of the orders reads, over [server].
class OrderDesk {
  OrderDesk(this.server)
      : orders = OrderController(orderServiceInterface: server),
        details = OrderDetailsController(orderDetailsServiceInterface: server),
        couriers = DeliveryManController(deliveryServiceInterface: server);

  final OrderServer server;
  final OrderController orders;
  final OrderDetailsController details;
  final DeliveryManController couriers;

  Future<void> open(WidgetTester tester, WidgetBuilder page,
          {double width = 390,
          double height = 1400,
          Brightness brightness = Brightness.dark,
          Locale locale = const Locale('en'),
          List<SingleChildWidget> also = const <SingleChildWidget>[]}) =>
      openInTheShop(tester, page,
          width: width,
          height: height,
          brightness: brightness,
          locale: locale,
          providers: <SingleChildWidget>[
            ChangeNotifierProvider<OrderController>.value(value: orders),
            ChangeNotifierProvider<OrderDetailsController>.value(
                value: details),
            ChangeNotifierProvider<DeliveryManController>.value(
                value: couriers),
            ...also,
          ]);
}
