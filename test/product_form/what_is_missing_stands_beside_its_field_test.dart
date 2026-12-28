import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_next_screen.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/figure_field_widget.dart';

import 'the_form_of_a_product.dart';

void main() {
  Future<void> goOn(WidgetTester tester) async {
    await tester.tap(find.byType(LavkooBusyButtonWidget));
    await tester.pumpAndSettle();
  }

  List<String> faults(WidgetTester tester) => <String>[
        for (final LavkooFaultWidget fault in tester
            .widgetList<LavkooFaultWidget>(find.byType(LavkooFaultWidget)))
          fault.words,
      ];

  testWidgets(
      'a chapter that lacks something says so beside each field and stays',
      (WidgetTester tester) async {
    final FormOfAProduct it = await FormOfAProduct.open(tester,
        page: (ProductDraft draft) => AddProductScreen(draft: draft));
    expect(faults(tester), isEmpty, reason: 'nobody is blamed before trying');

    it.draft.form.productCode.text = 'rose-7';
    await goOn(tester);

    expect(find.byType(AddProductScreen), findsOneWidget);
    expect(
        faults(tester),
        <String>[
          'Write the name in every language',
          'Write the description in every language',
          'English letters and digits only, 20 at most',
          'Choose a category',
          'Choose how it is sold',
        ],
        reason: 'the server takes letters and digits only');
  });

  testWidgets(
      'a name that is missing in one language is asked for by that language',
      (WidgetTester tester) async {
    final FormOfAProduct it = await FormOfAProduct.open(tester,
        page: (ProductDraft draft) => AddProductScreen(draft: draft));
    it.draft.form.titleControllerList.first.text = 'Rose cream';
    await goOn(tester);

    expect(faults(tester).first, contains('Arabic'));
  });

  testWidgets(
      'a discount that leaves nothing to pay is told under the discount',
      (WidgetTester tester) async {
    final FormOfAProduct it = await FormOfAProduct.open(tester,
        page: (ProductDraft draft) => AddProductNextScreen(draft: draft));
    it.draft.form
      ..unitPriceController.text = '40'
      ..setDiscountTypeIndex(1, true)
      ..discountController.text = '40';
    await goOn(tester);

    expect(faults(tester), hasLength(1));
    expect(find.byType(AddProductNextScreen), findsOneWidget);

    it.draft.form.discountController.text = '10';
    await tester.pumpAndSettle();
    expect(faults(tester), isEmpty, reason: 'it goes as soon as it is right');
  });

  testWidgets('a price can be typed without the field letting go of it',
      (WidgetTester tester) async {
    final FormOfAProduct it = await FormOfAProduct.open(tester,
        page: (ProductDraft draft) => AddProductNextScreen(draft: draft));
    await goOn(tester);
    expect(faults(tester), isNotEmpty);

    final Finder price = find.descendant(
        of: find.byWidgetPredicate((Widget field) =>
            field is FigureFieldWidget &&
            field.controller == it.draft.form.unitPriceController),
        matching: find.byType(EditableText));
    await tester.tap(price);
    await tester.pump();
    tester.testTextInput.enterText('4');
    await tester.pumpAndSettle();

    expect(tester.widget<EditableText>(price).focusNode.hasFocus, isTrue);
  });
}
