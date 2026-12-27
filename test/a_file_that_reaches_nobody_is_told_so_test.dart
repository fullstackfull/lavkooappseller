import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/upload.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';

import 'support/a_page_with_words.dart';

void main() {
  test('a form that reaches nobody is answered and not thrown', () async {
    for (final Object thrown in <Object>[
      http.ClientException('no route'),
      const SocketException('no route')
    ]) {
      final http.StreamedResponse answer = await http.runWithClient(
        () => Upload.send(
            http.MultipartRequest('POST', Uri.parse('http://127.0.0.1:1/'))),
        () => MockClient((_) async => throw thrown),
      );
      expect(answer.statusCode, Upload.unreachable);
    }
  });

  test('every form of the app is sent by the one that answers', () {
    final List<String> alone = <String>[
      for (final FileSystemEntity file
          in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.endsWith('remote/upload.dart') &&
            file.readAsStringSync().contains('.send()'))
          file.path,
    ];

    expect(alone, isEmpty);
  });

  testWidgets('it is told as the lack of a connection it is',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold());

    expect(
        ApiChecker.wordsOf(ApiChecker.refusalOf(Upload.unreachable, ''),
            navigatorKey.currentContext!),
        contains('إنترنت'));
  });
}
