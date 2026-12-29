import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';

import 'support/fake_service.dart';
import 'support/harness.dart';
import 'support/level_two.dart';

/// The home of a grant that holds more parts of the platform than the bar at its foot has places for.
void main() {
  late FakePlatformAdminService service;
  late PlatformAdminController controller;

  const List<String> watching = <String>[
    'Overview',
    'Orders',
    'Returns',
    'Products',
    'Inventory',
    'Vendors',
    'Shipping',
    'Alerts',
    'Health',
    'Reports',
    'Settings',
    'Sessions',
    'Audit log',
  ];
  const List<String> dailyOperations = <String>[
    'Support issues',
    'Stock reviews',
    'Market log',
    'Market settings',
    'Shop task decisions',
  ];

  Future<void> signInAtLevel(int level) async {
    service = FakePlatformAdminService();
    answerTheDailyOperations(service);
    controller = PlatformAdminController(
        platformAdminServiceInterface: service,
        now: () => DateTime.utc(2026, 11, 17, 10));
    service.onRestore = () async =>
        PlatformAdminResult<PlatformAdminProfile?>.success(
            everythingAtLevel(level));
    await controller.restoreSession();
  }

  Future<void> settle(WidgetTester tester) async {
    for (int frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpHome(WidgetTester tester,
      {Locale locale = PlatformAdminHarness.english,
      double textScale = 1.0,
      Size size = PlatformAdminHarness.phone}) async {
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(tester,
        home: const PlatformAdminHomeScreen(),
        controller: controller,
        locale: locale,
        textScale: textScale));
    await settle(tester);
  }

  Finder bar() => find.byType(LavkooNavBarWidget);
  Finder inBar(String label) =>
      find.descendant(of: bar(), matching: find.text(label));
  Finder part(String label) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.widgetWithText(InkWell, label));
  Finder inTitle(String title) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(title));
  Finder lastPlace() =>
      find.descendant(of: bar(), matching: find.byType(InkResponse)).last;

  Future<void> openAllParts(WidgetTester tester) async {
    await tester.tap(lastPlace());
    await settle(tester);
  }

  Future<void> openPart(WidgetTester tester, String label) async {
    await openAllParts(tester);
    await tester.ensureVisible(part(label));
    await tester.pump();
    await tester.tap(part(label));
    await settle(tester);
  }

  testWidgets(
      'the bar keeps four parts and gives its last place to all the others',
      (WidgetTester tester) async {
    await signInAtLevel(2);
    await pumpHome(tester);

    expect(find.descendant(of: bar(), matching: find.byType(InkResponse)),
        findsNWidgets(5));
    for (final String label in <String>[
      'Overview',
      'Orders',
      'Alerts',
      'Vendors',
      'More'
    ]) {
      expect(inBar(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('every part of the grant is offered once, and each one opens',
      (WidgetTester tester) async {
    await signInAtLevel(2);
    await pumpHome(tester);

    for (final String label in <String>[...watching, ...dailyOperations]) {
      await openAllParts(tester);
      expect(part(label), findsOneWidget, reason: label);
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await settle(tester);

      await openPart(tester, label);
      expect(find.byType(BottomSheet), findsNothing);
      expect(inTitle(label), findsOneWidget, reason: label);
      expect(
          tester.widget<LavkooNavBarWidget>(bar()).currentIndex,
          <String>['Overview', 'Orders', 'Alerts', 'Vendors'].contains(label)
              ? lessThan(4)
              : 4,
          reason: 'the bar shows where the reader is: $label');
    }
  });

  testWidgets('a grant that only watches is not offered the daily operations',
      (WidgetTester tester) async {
    await signInAtLevel(1);
    await pumpHome(tester);
    await openAllParts(tester);

    for (final String label in watching) {
      expect(part(label), findsOneWidget, reason: label);
    }
    expect(find.text('Daily operations'), findsNothing);
    for (final String label in dailyOperations) {
      expect(find.text(label), findsNothing, reason: label);
    }
  });

  testWidgets('a level nobody implemented is offered nothing',
      (WidgetTester tester) async {
    await signInAtLevel(3);
    await pumpHome(tester);

    expect(bar(), findsNothing);
  });

  testWidgets(
      'closing the list of parts without choosing leaves the reader where they were',
      (WidgetTester tester) async {
    await signInAtLevel(2);
    await pumpHome(tester);
    await openAllParts(tester);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await settle(tester);

    expect(inTitle('Overview'), findsOneWidget);
  });

  for (final Locale locale in <Locale>[
    PlatformAdminHarness.english,
    PlatformAdminHarness.arabic
  ]) {
    testWidgets(
        'on the narrowest phone with letters twice their size every part fits, in ${locale.languageCode}',
        (WidgetTester tester) async {
      await signInAtLevel(2);
      controller.selectMarket('SA');
      await pumpHome(tester,
          locale: locale, textScale: 2, size: PlatformAdminHarness.narrowPhone);
      expect(tester.takeException(), isNull);

      await openAllParts(tester);
      final int parts = tester
          .widgetList(find.descendant(
              of: find.byType(BottomSheet), matching: find.byType(InkWell)))
          .length;
      expect(parts, greaterThanOrEqualTo(18));
      expect(tester.takeException(), isNull);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
    });
  }

  testWidgets('what the daily operations say is read on their pages',
      (WidgetTester tester) async {
    await signInAtLevel(2);
    controller.selectMarket('SA');
    await pumpHome(tester);

    const Map<String, List<String>> said = <String, List<String>>{
      'Support issues': <String>[
        'The parcel arrived open',
        'Which address is on my invoice?'
      ],
      'Stock reviews': <String>[
        'Counted twelve on the shelf, the page says three.'
      ],
      'Market log': <String>[
        'The courier collects at four this week, not at six.'
      ],
      'Market settings': <String>['support_note', 'contact_hours'],
      'Shop task decisions': <String>['Shop number: 3', 'Shop number: 6'],
    };
    for (final MapEntry<String, List<String>> page in said.entries) {
      await openPart(tester, page.key);
      for (final String words in page.value) {
        await tester.scrollUntilVisible(find.text(words), 120,
            scrollable: find.byType(Scrollable).first);
        expect(find.text(words), findsOneWidget, reason: page.key);
      }
      expect(tester.takeException(), isNull, reason: page.key);
    }
  });

  testWidgets(
      'the back button of the phone goes to the part that was in front before, and leaves only from the first',
      (WidgetTester tester) async {
    await signInAtLevel(2);
    await pumpHome(tester);
    await openPart(tester, 'Alerts');
    await openPart(tester, 'Market log');

    expect(await tester.binding.handlePopRoute(), isTrue);
    await settle(tester);
    expect(inTitle('Alerts'), findsOneWidget);

    await tester.tap(find.descendant(
        of: find.byType(AppBar), matching: find.byIcon(Icons.arrow_back_ios)));
    await settle(tester);
    expect(inTitle('Overview'), findsOneWidget);
    expect(
        tester
            .widget<PopScope<Object?>>(find
                .byWidgetPredicate((Widget widget) => widget is PopScope)
                .first)
            .canPop,
        isTrue);
  });

  testWidgets(
      'a question that is closed while it is being answered leaves the page standing',
      (WidgetTester tester) async {
    await signInAtLevel(2);
    controller.selectMarket('SA');
    await pumpHome(tester);

    for (final (String page, String button) in <(String, String)>[
      ('Stock reviews', 'Ask the seller to review stock'),
      ('Support issues', 'Assign'),
    ]) {
      await openPart(tester, page);
      await tester.tap(find.text(button).first);
      await settle(tester);
      await tester.enterText(
          find
              .descendant(
                  of: find.byType(BottomSheet),
                  matching: find.byType(TextField))
              .first,
          '12');
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(tester.takeException(), isNull, reason: page);
      expect(find.byType(BottomSheet), findsNothing);
      expect(inTitle(page), findsOneWidget);
    }
  });
}
