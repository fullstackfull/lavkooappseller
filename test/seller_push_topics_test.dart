import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/notification/seller_push_topics.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// K-11 and K-V4: a seller's device is subscribed to the maintenance topic of the market it is working in, as well as to the platform-wide
/// ones.
///
/// The platform has had one seller maintenance topic since it had one market. With six markets that is wrong in both directions: a
/// maintenance of Kuwait on the platform-wide topic tells every Saudi seller to stop working, and a seller who works in both is told the same
/// thing whichever market they are looking at.
///
/// The first test is the one that protects what exists: with storefronts off the list is exactly the list the app has always subscribed to.
///
/// The server builds the same name from its own rule (`StorefrontPushTopics`). A mismatch between the two is SILENT -- the message goes
/// nowhere and nobody is told -- so the name is pinned here in full rather than built from the same expression the code uses.
void main() {
  group('the topics of a market', () {
    test('with storefronts off the list is the one the app has always subscribed to', () {
      expect(
        SellerPushTopics.forMarket(MarketScope.kuwait, storefrontsEnabled: false),
        <String>[AppConstants.topic, AppConstants.maintenanceModeTopic],
      );
      expect(SellerPushTopics.maintenanceOf(MarketScope.kuwait, storefrontsEnabled: false), isNull);
    });

    test('a market adds its own maintenance topic and keeps the platform-wide ones', () {
      expect(
        SellerPushTopics.forMarket(MarketScope.kuwait, storefrontsEnabled: true),
        <String>['lavkoo_seller', 'maintenance_mode_start_vendor', 'maintenance_mode_start_vendor_KW'],
        reason: 'the platform-wide topics still carry what is true of the whole platform',
      );
    });

    test('the market topic is the platform topic with the market code appended', () {
      expect(SellerPushTopics.maintenanceOf(MarketScope.kuwait, storefrontsEnabled: true), 'maintenance_mode_start_vendor_KW');
      expect(SellerPushTopics.maintenanceOf(MarketScope.bahrain, storefrontsEnabled: true), 'maintenance_mode_start_vendor_BH');
    });

    test('All Markets names no market, so it adds nothing', () {
      expect(SellerPushTopics.maintenanceOf(MarketScope.allMarkets, storefrontsEnabled: true), isNull);
      expect(
        SellerPushTopics.forMarket(MarketScope.allMarkets, storefrontsEnabled: true),
        <String>[AppConstants.topic, AppConstants.maintenanceModeTopic],
      );
      expect(SellerPushTopics.maintenanceOf(null, storefrontsEnabled: true), isNull);
    });
  });

  group('changing market', () {
    test('leaves the old market and takes up the new one, and touches nothing else', () {
      final TopicChange change = SellerPushTopics.switching(
        from: MarketScope.saudiArabia,
        to: MarketScope.kuwait,
        storefrontsEnabled: true,
      );

      expect(change.unsubscribe, <String>['maintenance_mode_start_vendor_SA']);
      expect(change.subscribe, <String>['maintenance_mode_start_vendor_KW']);
      expect(
        change.unsubscribe,
        isNot(contains(AppConstants.maintenanceModeTopic)),
        reason: 'the platform-wide topic is not the market\'s to drop',
      );
      expect(change.unsubscribe, isNot(contains(AppConstants.topic)));
    });

    test('a change to the same market changes nothing', () {
      expect(
        SellerPushTopics.switching(from: MarketScope.kuwait, to: MarketScope.kuwait, storefrontsEnabled: true).isEmpty,
        isTrue,
      );
    });

    test('with storefronts off a change of market changes no subscription', () {
      expect(
        SellerPushTopics.switching(from: MarketScope.saudiArabia, to: MarketScope.kuwait, storefrontsEnabled: false).isEmpty,
        isTrue,
      );
    });

    test('a move from or to All Markets only takes up or leaves the one market', () {
      final TopicChange intoAMarket = SellerPushTopics.switching(
        from: MarketScope.allMarkets,
        to: MarketScope.kuwait,
        storefrontsEnabled: true,
      );
      expect(intoAMarket.unsubscribe, isEmpty, reason: 'there was no market topic to leave');
      expect(intoAMarket.subscribe, <String>['maintenance_mode_start_vendor_KW']);

      final TopicChange outOfAMarket = SellerPushTopics.switching(
        from: MarketScope.kuwait,
        to: MarketScope.allMarkets,
        storefrontsEnabled: true,
      );
      expect(outOfAMarket.unsubscribe, <String>['maintenance_mode_start_vendor_KW']);
      expect(outOfAMarket.subscribe, isEmpty);
    });

    test('a first sign-in with no previous market takes up the new market only', () {
      final TopicChange change = SellerPushTopics.switching(from: null, to: MarketScope.bahrain, storefrontsEnabled: true);

      expect(change.unsubscribe, isEmpty);
      expect(change.subscribe, <String>['maintenance_mode_start_vendor_BH']);
    });
  });

  /// Every place in this app that puts a device on a topic, accounted for.
  ///
  /// The cases above prove what `SellerPushTopics` ANSWERS. They say nothing about who asks it, and a file that subscribed to a topic of
  /// its own -- a marketing name, a shop-wide name, a name a build was given by hand -- would pass all of them: the device would simply
  /// also be on a topic nobody had reconciled with a publisher, and FCM would report success.
  ///
  /// The customer app asserts the same completeness over its own four call sites (`lavkooapp test/push_topic_inventory_test.dart`), and
  /// the backend reconciles every topic it publishes with who hears it (`EveryTopicHasAPublisherAndASubscriberTest`). This is this app's
  /// end of that: the inventory is one file, and it is asserted to be the whole of it.
  ///
  /// IT IS A TEXT SCAN, with the limit that implies: a call reached through another helper would pass. What it catches is the regression
  /// that matters -- a second subscriber appearing somewhere nobody looked.
  group('every topic this app subscribes or unsubscribes', () {
    test('is asked for from exactly the one file that does it', () {
      final Map<String, String> sources = <String, String>{
        for (final FileSystemEntity entity in Directory('lib').listSync(recursive: true))
          if (entity is File && entity.path.endsWith('.dart'))
            entity.path: entity
                .readAsStringSync()
                .split('\n')
                .where((String line) => !line.trimLeft().startsWith('//'))
                .join('\n'),
      };
      final RegExp call = RegExp(r'(?:un)?subscribeToTopic|unsubscribeFromTopic');

      expect(
        <String>[
          for (final String path in sources.keys)
            if (call.hasMatch(sources[path]!)) path,
        ],
        <String>['lib/features/auth/domain/repositories/auth_repository.dart'],
        reason:
            'the device token update and the sign-out are the only places this app touches a topic, and both go through SellerPushTopics. '
            'A new one here is a topic nobody has reconciled with a backend publisher: say which publisher sends to it, or do not join it.',
      );
    });

    test('is the list SellerPushTopics answers, and no name written out beside it', () {
      final String repository = File('lib/features/auth/domain/repositories/auth_repository.dart').readAsStringSync();

      expect(repository, contains('SellerPushTopics.forMarket'));
      expect(
        RegExp(r'''(?:un)?subscribe(?:To|From)Topic\(\s*['"]''').hasMatch(repository),
        isFalse,
        reason: 'a topic name written as a string at the call site is one this app can rename without SellerPushTopics or its tests noticing',
      );
    });
  });
}
