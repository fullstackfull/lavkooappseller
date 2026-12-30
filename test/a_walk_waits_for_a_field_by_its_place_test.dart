import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'served_world/a_seller.dart';

/// The walk of `served_world` runs on slow machines, where a page comes late and is drawn anew while somebody reads it.
void main() {
  testWidgets('a field that is away for a moment is waited for',
      (WidgetTester tester) async {
    final Future<void> soon = Future<void>.delayed(const Duration(seconds: 2));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: FutureBuilder<void>(
      future: soon,
      builder: (BuildContext context, AsyncSnapshot<void> waited) => Column(
          children: waited.connectionState == ConnectionState.done
              ? const <Widget>[TextField(), TextField()]
              : const <Widget>[]),
    ))));
    final Finder fields = find.byType(TextField);
    expect(fields, findsNothing);

    await ASeller(tester).write(fields, 'the password', at: 1);

    expect(
        tester
            .widgetList<EditableText>(find.byType(EditableText))
            .map((EditableText field) => field.controller.text),
        <String>['', 'the password']);
  });

  testWidgets('a field that never comes fails the walk and says what was there',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body:
                Column(children: <Widget>[Text('the sign-in'), TextField()]))));

    String? said;
    try {
      await ASeller(tester)
          .write(find.byType(TextField), 'x', at: 1, seconds: 1);
    } on TestFailure catch (failure) {
      said = failure.message;
    }

    expect(said, allOf(contains('2 wanted'), contains('the sign-in')));
  });
}
