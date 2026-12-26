import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/repositories/platform_offers_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/services/platform_offers_service.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';

import '../../flows/support/flow_harness.dart';
import '../../flows/support/scripted_adapter.dart';

const String offersPath = '/api/v3/seller/platform-offers';

/// A platform that asks a shop to share its discounts, behind the app's own client: it keeps what the shop answers the way
/// `PlatformOfferController` does, so a page shows what the server says after an answer and not what the app supposed.
class Marketplace {
  Marketplace(
      {this.isOffered = true,
      List<Map<String, Object?>>? offers,
      this.agreedBeforehand})
      : offers = offers ?? <Map<String, Object?>>[anOffer()];

  bool isOffered;
  List<Map<String, Object?>> offers;
  Map<String, Object?>? agreedBeforehand;
  List<Map<String, Object?>> decisions = <Map<String, Object?>>[];

  /// What every request meets instead of an answer: no signal, a role that may not, a server from before these offers.
  ScriptedAnswer? refusesWith;

  late final ScriptedAdapter wire = ScriptedAdapter(
      (RecordedRequest request) => refusesWith ?? _answer(request));

  late final PlatformOffersController controller;

  Future<Marketplace> open() async {
    final DioClient client = await FlowHarness.client(wire);
    controller = PlatformOffersController(
        service: PlatformOffersService(
            repository: PlatformOffersRepository(dioClient: client)));

    return this;
  }

  List<String> get asked => <String>[
        for (final RecordedRequest request in wire.requests)
          '${request.method} ${request.path}'
      ];

  RecordedRequest sent(String method, String path) =>
      wire.requests.lastWhere((RecordedRequest request) =>
          request.method == method && request.path == path);

  ScriptedAnswer _answer(RecordedRequest request) =>
      switch ('${request.method} ${request.path}') {
        'GET $offersPath' => _offers(),
        'GET $offersPath/history' => _history(request),
        'POST $offersPath/answer' => _decide(request.fields),
        'PUT $offersPath/standing-agreement' =>
          _agreeBeforehand(request.fields),
        'DELETE $offersPath/standing-agreement' => _end(),
        final String unknown =>
          throw StateError('The platform has no $unknown'),
      };

  ScriptedAnswer _offers() => ScriptedAnswer.json(<String, Object?>{
        'is_offered': isOffered,
        'offers': isOffered ? offers : <Object>[],
        'agreed_beforehand': agreedBeforehand,
      });

  ScriptedAnswer _decide(Map<String, Object?> fields) {
    final Map<String, Object?>? offer = offers
        .where((Map<String, Object?> offer) => offer['key'] == fields['offer'])
        .firstOrNull;
    if (offer == null)
      return refusal('This offer ended or its terms changed, read it again',
          status: 404);

    final bool isAgreed = fields['decision'] == 'accepted';
    offer.addAll(<String, Object?>{
      'state': isAgreed ? 'agreed' : 'refused',
      'shop_pays_now': isAgreed,
      'answered': aPerson(by: 'Sara'),
    });

    return ScriptedAnswer.json(
        <String, Object?>{'message': 'Your answer is saved', 'offer': offer});
  }

  ScriptedAnswer _agreeBeforehand(Map<String, Object?> fields) {
    agreedBeforehand = <String, Object?>{...fields, ...aPerson(by: 'Sara')};

    return _offers();
  }

  ScriptedAnswer _end() {
    agreedBeforehand = null;

    return _offers();
  }

  ScriptedAnswer _history(RecordedRequest request) {
    final int limit = int.parse(request.query['limit']!);
    final int page = int.parse(request.query['offset']!);
    final int from = min((page - 1) * limit, decisions.length);

    return ScriptedAnswer.json(<String, Object?>{
      'total_size': decisions.length,
      'limit': limit,
      'offset': page,
      'history': decisions.sublist(from, min(from + limit, decisions.length)),
    });
  }
}

ScriptedAnswer refusal(String words, {int status = 403}) =>
    ScriptedAnswer.json(<String, Object?>{
      'errors': <Object>[
        <String, Object?>{'code': 'offer', 'message': words}
      ]
    }, status: status);

Map<String, Object?> aPerson(
        {required String by,
        String type = 'seller',
        String through = 'seller_app'}) =>
    <String, Object?>{
      'by': by,
      'by_type': type,
      'through': through,
      'at': '2026-12-03T15:40:00+03:00'
    };

/// A coupon of ten percent of which the shop is asked for forty.
Map<String, Object?> anOffer({
  String key = 'terms-of-ten',
  String title = 'Winter ten',
  String code = 'WINTER10',
  String state = 'waiting',
  bool shopPaysNow = false,
  Map<String, Object?>? answered,
}) =>
    <String, Object?>{
      'key': key,
      'source': 'coupon',
      'title': title,
      'code': code,
      'who_is_asked_to_pay': 'shared',
      'shop_percent': 40,
      'discount_percent': 10,
      'shop_pays_of_each_hundred_sold': 4,
      'terms': <String, Object?>{
        'coupon_type': 'discount_on_purchase',
        'starts': '2026-12-01',
        'ends': '2026-12-31',
        'market': 'KW',
      },
      'amounts': <String, Object?>{
        'discount': null,
        'maximum_discount': '3.500KD',
        'minimum_purchase': '20.000KD'
      },
      'products': <Object>[],
      'state': state,
      'shop_pays_now': shopPaysNow,
      'answered': answered,
    };

/// A set whose whole discount is asked of the shop, agreed to by somebody of the staff in the panel.
Map<String, Object?> aSet() => <String, Object?>{
      'key': 'terms-of-the-set',
      'source': 'set',
      'title': 'A complete routine for the morning and the evening',
      'code': null,
      'who_is_asked_to_pay': 'seller',
      'shop_percent': 100,
      'discount_percent': 12.5,
      'shop_pays_of_each_hundred_sold': 12.5,
      'terms': <String, Object?>{'market': 'SA', 'starts': null, 'ends': null},
      'amounts': null,
      'products': <Object>[
        <String, Object?>{'id': 1, 'name': 'Gentle face wash 200 ml'},
        <String, Object?>{
          'id': 2,
          'name': 'Day cream with sun protection 50 ml'
        },
      ],
      'state': 'agreed',
      'shop_pays_now': true,
      'answered':
          aPerson(by: 'Hala', type: 'seller_staff', through: 'vendor_panel'),
    };

Map<String, Object?> theBounds() => <String, Object?>{
      'shop_percent_up_to': 50,
      'discount_percent_up_to': 15.5,
      'until': '2027-06-30',
      ...aPerson(by: 'Sara'),
    };

Map<String, Object?> aDecision(int number,
        {String source = 'coupon', String decision = 'accepted'}) =>
    <String, Object?>{
      'source': source,
      'title': source == 'standing' ? null : 'Offer number $number',
      'code': source == 'coupon' ? 'CODE$number' : null,
      'shop_percent': 25,
      'discount_percent_up_to': source == 'standing' ? 15.5 : null,
      'until': source == 'standing' ? '2027-06-30' : null,
      'decision': decision,
      ...aPerson(by: 'Sara'),
    };

SellerPermissionController staffWhoMay(List<String> permissions) =>
    SellerPermissionController(enabled: true)
      ..apply(SellerPermissionScope.fromPrincipal(<String, dynamic>{
        'principal_type': 'staff',
        'role': 'A role',
        'permissions': permissions
      }));

/// Lets a request that a tap started come back, and the page draw it.
Future<void> letItAnswer(WidgetTester tester) async {
  for (int turn = 0; turn < 12; turn++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> tapOn(WidgetTester tester, Finder what) async {
  await tester.ensureVisible(what);
  await tester.pump();
  await tester.tap(what);
  await letItAnswer(tester);
}

Finder textField(int index) => find.byType(TextField).at(index);
