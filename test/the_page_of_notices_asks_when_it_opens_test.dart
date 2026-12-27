import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/notification/controllers/notification_controller.dart';
import 'package:syriacosmeticsmanger/features/notification/domain/services/notification_service_interface.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';

import 'support/a_page_with_words.dart';

class _Notices implements NotificationServiceInterface {
  int asked = 0;

  @override
  Future<ApiResponse> getNotificationList(int offset) async {
    asked++;
    return asked == 1
        ? ApiResponse.withError('no')
        : answered(<String, Object>{
            'total_size': 1,
            'limit': 20,
            'offset': 1,
            'new_notification': 1,
            'notification': <Object>[
              <String, Object?>{
                'id': 9,
                'title': 'New label size',
                'description': 'Smaller',
                'created_at': '2026-12-27T12:58:42.000000Z',
                'notification_seen_status': 0
              },
            ],
          });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  testWidgets('it asks when it opens, and can be asked again after no answer',
      (WidgetTester tester) async {
    final _Notices server = _Notices();
    final NotificationController notices =
        NotificationController(notificationServiceInterface: server);
    await openWithWords(tester, const NotificationScreen(),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<NotificationController>.value(value: notices),
        ]);
    await tester.pump(const Duration(seconds: 1));
    expect(server.asked, 1);
    expect(find.text('New label size'), findsNothing);

    await tester.fling(
        find.byType(SingleChildScrollView).first, const Offset(0, 400), 1000);
    for (int past = 0; past < 20; past++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(server.asked, 2);
    expect(find.text('New label size'), findsOneWidget);
  });
}
