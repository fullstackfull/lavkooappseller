import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/helper/store_log.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// One place that writes into the log of the phone.
typedef _Line = ({String place, String what, String words, bool isDebugOnly});

class _Lines extends RecursiveAstVisitor<void> {
  _Lines(this.path);

  final String path;
  final List<_Line> found = <_Line>[];

  static const Set<String> _ways = <String>{
    'print',
    'debugPrint',
    'debugPrintStack',
    'debugPrintSynchronously',
    'log',
  };

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null && _ways.contains(node.methodName.name)) {
      found.add((
        place: '$path: ${node.toSource()}',
        what: node.methodName.name,
        words: _valuesIn(node.argumentList),
        isDebugOnly: _isDebugOnly(node),
      ));
    }
    super.visitMethodInvocation(node);
  }

  /// What is put into the line, without the words that stand around it.
  static String _valuesIn(ArgumentList written) {
    final _Values values = _Values();
    for (final Expression one in written.arguments) {
      if (one is StringLiteral) {
        one.accept(values);
      } else {
        values.found.add(one.toSource());
      }
    }
    return values.found.join(' ');
  }

  static bool _isDebugOnly(AstNode node) {
    AstNode inner = node;
    for (AstNode? outer = node.parent; outer != null; outer = outer.parent) {
      if (outer is IfStatement &&
          identical(outer.thenStatement, inner) &&
          RegExp(r'(?<!!)\bkDebugMode\b')
              .hasMatch(outer.expression.toSource())) {
        return true;
      }
      if (outer is AssertStatement) return true;
      inner = outer;
    }
    return false;
  }
}

class _Values extends RecursiveAstVisitor<void> {
  final List<String> found = <String>[];

  @override
  void visitInterpolationExpression(InterpolationExpression node) =>
      found.add(node.expression.toSource());
}

/// What a line may not name in any build: whoever holds the token, the password or the form is that person.
final RegExp _personal = RegExp(
    r'headers|\.fields|[Tt]oken(?!\.type)|[Pp]assword|toJson\(\)|toMap\(\)|[Bb]ody|title|phone|data|payload');

class _Shop implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(RequestOptions options,
          Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async =>
      ResponseBody.fromString('{}', 200);
}

void main() {
  final List<_Line> lines = <_Line>[
    for (final File file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File file) => file.path.endsWith('.dart')))
      ...(() {
        final _Lines reader = _Lines(file.path);
        parseString(content: file.readAsStringSync(), throwIfDiagnostics: false)
            .unit
            .accept(reader);
        return reader.found;
      })(),
  ];

  test('there are lines to read', () => expect(lines, isNotEmpty));

  test('print stands behind the debug build', () {
    expect(
        lines
            .where((_Line it) => it.what == 'print' && !it.isDebugOnly)
            .map((_Line it) => it.place)
            .join('\n'),
        isEmpty);
  });

  test('no build writes a token, a header, a form or what a push says', () {
    expect(
        lines
            .where((_Line it) => _personal.hasMatch(it.words))
            .map((_Line it) => it.place)
            .join('\n'),
        isEmpty);
  });

  test('the app is silenced before anything else runs', () {
    final String main = File('lib/main.dart').readAsStringSync();
    final int silenced = main.indexOf('writeNothingInAStoreBuild();');

    expect(silenced, isNonNegative);
    expect(silenced, lessThan(main.indexOf('ensureInitialized()')));
  });

  test('a store build writes nothing, a debug build does', () {
    final DebugPrintCallback before = debugPrint;
    final List<String?> written = <String?>[];
    debugPrint = (String? line, {int? wrapWidth}) => written.add(line);
    addTearDown(() => debugPrint = before);

    writeNothingInAStoreBuild(isStore: false);
    debugPrint('for a developer');
    writeNothingInAStoreBuild(isStore: true);
    debugPrint('Authorization: Bearer of somebody');

    expect(written, <String>['for a developer']);
    debugPrint = before;
  });

  test('a file that is sent writes neither who sends it nor its form',
      () async {
    SharedPreferences.setMockInitialValues(
        <String, Object>{AppConstants.token: 'pass-of-a-seller'});
    final DioClient client = DioClient(
      'https://shop.test',
      Dio()..httpClientAdapter = _Shop(),
      loggingInterceptor: LoggingInterceptor(),
      sharedPreferences: await SharedPreferences.getInstance(),
    );
    final List<String> written = <String>[];

    await runZoned(
      () => client.postMultipart('/api/v3/seller/upload',
          data: <String, dynamic>{'account_no': '99-secret-99'}),
      zoneSpecification: ZoneSpecification(
          print: (_, __, ___, String line) => written.add(line)),
    );

    expect(client.dio!.options.headers.toString(), contains('pass-of-a'),
        reason: 'the request does carry it');
    expect(written.join(), isNot(contains('pass-of-a-seller')));
    expect(written.join(), isNot(contains('99-secret-99')));
  });
}
