import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_screen.dart';

import 'product_form/the_form_of_a_product.dart';

void main() {
  testWidgets(
      'the page that is leaving after a save does not ask for the names that were emptied',
      (WidgetTester tester) async {
    final FormOfAProduct it = await FormOfAProduct.open(tester,
        page: (ProductDraft draft) => AddProductScreen(draft: draft));
    it.draft.form.titleControllerList.first.text = 'Clay mask';
    await tester.pump();
    expect(find.text('Clay mask'), findsOneWidget);

    it.draft.form.titleControllerList.clear();
    it.draft.form.descriptionControllerList.clear();
    it.draft.form.notifyListeners();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
