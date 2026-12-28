import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_body.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/repositories/profile_repository.dart';

import 'market_selector/support/market_support.dart';
import 'market_selector/support/recording_adapter.dart';

/// What the form of the profile sent, as the server reads it.
Future<String> _sentWith(WidgetTester tester, ProfileBody seller) async {
  await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const SizedBox.shrink()));
  final SharedPreferences preferences = await preferencesWith();
  final List<String> bodies = <String>[];

  await tester.runAsync(
    () => http.runWithClient(
      () => ProfileRepository(
              dioClient: clientOn(preferences, RecordingAdapter()),
              sharedPreferences: preferences)
          .updateProfile(
              ProfileInfoModel(
                  fName: 'A new name',
                  lName: 'Tajribi',
                  phone: '+966550000005'),
              seller,
              null,
              'dummy-session-token-for-the-tests',
              ''),
      () => MockClient((http.Request request) async {
        bodies.add(request.body);

        return http.Response('{}', 200);
      }),
    ),
  );

  return bodies.single;
}

/// The value the body gives a field, or null when it does not name it.
String? _valueOf(String field, String body) =>
    RegExp('name="$field"\\r\\n\\r\\n([^\\r]*)').firstMatch(body)?.group(1);

/// The server sets the seller's bank account by what this form names. A seller who corrected their name once found the account they
/// are paid to empty.
void main() {
  testWidgets('a new name is sent with the bank account as it stands',
      (WidgetTester tester) async {
    final String body = await _sentWith(
        tester,
        ProfileBody(
            sMethod: '_put',
            bankName: 'Bank of the Test',
            branch: 'Riyadh',
            holderName: 'Salma Tajribi',
            accountNo: '000000000000'));

    expect(_valueOf('f_name', body), 'A new name');
    expect(_valueOf('bank_name', body), 'Bank of the Test');
    expect(_valueOf('branch', body), 'Riyadh');
    expect(_valueOf('holder_name', body), 'Salma Tajribi');
    expect(_valueOf('account_no', body), '000000000000');
  });

  testWidgets('a seller without a bank account is not given an empty one',
      (WidgetTester tester) async {
    final String body = await _sentWith(tester, ProfileBody(sMethod: '_put'));

    for (final String field in <String>[
      'bank_name',
      'branch',
      'holder_name',
      'account_no'
    ]) {
      expect(_valueOf(field, body), isNull);
    }
  });
}
