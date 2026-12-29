import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_shares_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  testWidgets('photographs laid over each other count those not shown',
      (WidgetTester tester) async {
    await showPart(
        tester,
        const LavkooPhotoStackWidget(
            urls: <String>['', '', '', ''], count: 9, shown: 3));
    expect(find.byType(LavkooPhotoWidget), findsNWidgets(3));
    expect(find.text('+6'), findsOneWidget);

    await showPart(tester, const LavkooPhotoStackWidget(urls: <String>['']));
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('a product is one button that says all about it',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    int opened = 0;
    Widget row({bool isOpening = false}) => LavkooProductRowWidget(
        url: '',
        name: 'Rose water',
        note: 'Sold 8',
        warning: 'Out in 6 days',
        figure: '75.50 SAR',
        isOpening: isOpening,
        onTap: () => opened++);
    await showPart(tester, row());

    final SemanticsNode said =
        tester.getSemantics(find.byType(LavkooProductRowWidget));
    for (final String words in <String>[
      'Rose water',
      'Sold 8',
      'Out in 6 days',
      '75.50'
    ]) {
      expect(said.label, contains(words));
    }
    expect(said, isSemantics(isButton: true, hasTapAction: true));
    await tester.tap(find.text('Rose water'));
    expect(opened, 1);

    await showPart(tester, row(isOpening: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    hearing.dispose();
  });

  testWidgets('stars are lit as far as the rating goes, from where one reads',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    const LavkooStarsWidget stars = LavkooStarsWidget(rating: 2.5, size: 20);
    const double wide = 20 * 5 * 1.16;

    await showPart(tester, stars);
    expect(find.bySemanticsLabel('2.5 / 5'), findsOneWidget);
    expect(
        find.byType(LavkooStarsWidget),
        paints
          ..path()
          ..clipRect(rect: const Rect.fromLTRB(0, 0, wide / 2, 20))
          ..path());

    await showPart(tester, stars, language: 'ar');
    expect(
        find.byType(LavkooStarsWidget),
        paints
          ..path()
          ..clipRect(rect: const Rect.fromLTRB(wide / 2, 0, wide, 20)));
    hearing.dispose();
  });

  testWidgets('shares are read with their figures and stand still at the end',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    String? opened;
    await showPart(
      tester,
      LavkooSharesWidget(shares: <LavkooShare>[
        const LavkooShare(name: 'Good', part: .7, figure: '70%'),
        LavkooShare(
            name: 'Weak',
            part: .3,
            figure: '30%',
            onTap: () => opened = 'Weak'),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(RegExp('Good\n70%')), findsOneWidget);
    await tester.tap(find.text('Weak'));
    expect(opened, 'Weak');
    hearing.dispose();
  });

  testWidgets('what one wrote stands at the end of the line one writes on',
      (WidgetTester tester) async {
    const Widget talk = Column(mainAxisSize: MainAxisSize.min, children: [
      LavkooBubbleWidget(isMine: false, child: Text('Hello')),
      LavkooBubbleWidget(isMine: true, when: '10:52', child: Text('Hi')),
    ]);
    double middleOf(String words) => tester.getCenter(find.text(words)).dx;

    await showPart(tester, talk);
    expect(middleOf('Hello'), lessThan(middleOf('Hi')));
    await showPart(tester, talk, language: 'ar');
    expect(middleOf('Hello'), greaterThan(middleOf('Hi')));
  });

  group('photographs seen large', () {
    Future<void> open(WidgetTester tester) async {
      await showPart(
        tester,
        Builder(
          builder: (BuildContext context) => TextButton(
              onPressed: () =>
                  showLavkooPhotos(context, const <String>['', '', ''], at: 1),
              child: const Text('see')),
        ),
      );
      await tester.tap(find.text('see'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
    }

    testWidgets('begin with the one that was touched, and go on aside',
        (WidgetTester tester) async {
      await open(tester);
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 900);
      await tester.pumpAndSettle();
      expect(find.text('3 / 3'), findsOneWidget);
    });

    testWidgets('close when they are pulled down, and come back when not far',
        (WidgetTester tester) async {
      await open(tester);
      await tester.timedDrag(find.byType(PageView), const Offset(0, 70),
          const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);

      await tester.timedDrag(find.byType(PageView), const Offset(0, 260),
          const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsNothing);
    });

    testWidgets('come near with two touches and are then moved, not closed',
        (WidgetTester tester) async {
      await open(tester);
      final Finder photo = find.byType(InteractiveViewer);
      await tester.tap(photo);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(photo);
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<InteractiveViewer>(photo)
              .transformationController!
              .value
              .getMaxScaleOnAxis(),
          2.5);

      await tester.timedDrag(find.byType(PageView), const Offset(0, 260),
          const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
    });
  });
}
