import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/services/return_service_interface.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/returns_screen.dart';

import 'support/a_page_with_words.dart';

class _Returns implements ReturnServiceInterface {
  @override
  Future<dynamic> getReturns({String? status, int offset = 1}) async =>
      answered(<String, dynamic>{'returns': <Object>[], 'total_size': 0});

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'the returns page asks for its list without disturbing the page being built',
      (WidgetTester tester) async {
    final ReturnController returns =
        ReturnController(returnServiceInterface: _Returns());
    int told = 0;
    returns.addListener(() => told++);

    await openWithWords(tester, const ReturnsScreen(),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<ReturnController>.value(value: returns),
        ]);

    expect(tester.takeException(), isNull);
    expect(told, greaterThan(1));
    expect(returns.isLoading, isFalse);
  });
}
