import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/controller/tutorial_controller.dart';

void main() {
  testWidgets('what is told while a page is being laid out is told after it',
      (WidgetTester tester) async {
    final TutorialController guide = TutorialController();
    await tester.pumpWidget(ChangeNotifierProvider<TutorialController>.value(
      value: guide,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: <Widget>[
          Consumer<TutorialController>(
              builder: (_, TutorialController guide, __) =>
                  Text('${guide.isVisible}')),
          LayoutBuilder(builder: (_, __) {
            guide.setVisibility(false);
            return const SizedBox();
          }),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(find.text('false'), findsOneWidget);
  });
}
