import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';

import '../support/a_part_of_the_kit.dart';

const Map<String, List<String>> _words = <String, List<String>>{
  'en': <String>['Home', 'Orders', 'Refunds', 'Products', 'Menu'],
  'ar': <String>['الرئيسية', 'الطلبات', 'المرتجعات', 'المنتجات', 'القائمة'],
};

void main() {
  Widget bar(String language, {int chosen = 0, ValueChanged<int>? onTap}) =>
      Align(
        alignment: Alignment.bottomCenter,
        child: LavkooNavBarWidget(
          currentIndex: chosen,
          onTap: onTap ?? (_) {},
          places: <LavkooNavPlace>[
            for (final (int index, String word) in _words[language]!.indexed)
              LavkooNavPlace(
                  icon: Icons.home_outlined,
                  label: word,
                  count: index == 1 ? 12 : null),
          ],
        ),
      );

  for (final String language in _words.keys) {
    testWidgets(
        'a word stands under every sign and touches no other, in $language on a narrow phone',
        (WidgetTester tester) async {
      await showPart(tester, bar(language),
          language: language, width: 320, textScale: 2);
      await tester.pumpAndSettle();

      final List<Rect> words = <Rect>[
        for (final String word in _words[language]!)
          tester.getRect(find.text(word)),
      ]..sort((Rect one, Rect other) => one.left.compareTo(other.left));
      for (int place = 1; place < words.length; place++) {
        expect(words[place].left, greaterThan(words[place - 1].right + 3));
      }

      final Rect glass = tester.getRect(find.byType(LavkooNavBarWidget));
      expect(words.first.left, greaterThan(glass.left + 14));
      expect(words.last.right, lessThan(glass.right - 14));
    });
  }

  testWidgets('its places are five equal ones, from the side of the reader',
      (WidgetTester tester) async {
    int? pressed;
    await showPart(tester, bar('ar', onTap: (int place) => pressed = place),
        language: 'ar');
    await tester.pumpAndSettle();

    final double first = tester.getCenter(find.text('الرئيسية')).dx;
    final double last = tester.getCenter(find.text('القائمة')).dx;
    expect(first, greaterThan(last));

    await tester.tapAt(
        Offset(last, tester.getCenter(find.byType(LavkooNavBarWidget)).dy));
    expect(pressed, 4);
  });

  testWidgets('says what waits there and which place is lit',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(tester, bar('en'));

    expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Orders'))),
        isSemantics(
            label: 'Orders, 12',
            isButton: true,
            hasSelectedState: true,
            isSelected: false,
            hasTapAction: true));
    expect(tester.getSemantics(find.bySemanticsLabel('Home')),
        isSemantics(isSelected: true, hasSelectedState: true));
    hearing.dispose();
  });

  testWidgets('is felt when another place is chosen, and not when the same is',
      (WidgetTester tester) async {
    final List<String> felt = feltSince(tester);
    await showPart(tester, bar('en'));

    await tester.tap(find.text('Home'));
    expect(felt, isEmpty);
    await tester.tap(find.text('Orders'));
    expect(felt, <String>['selectionClick']);
  });

  testWidgets('its lamp travels, or is there at once',
      (WidgetTester tester) async {
    await showPart(tester, bar('en'));
    await showPart(tester, bar('en', chosen: 4));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();

    await showPart(tester, bar('en', chosen: 0), isStill: true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
