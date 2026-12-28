import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

/// Answers some of the app's requests from files, so that a state can be drawn that the served world is not in at the moment:
/// a day with sales, a server that does not know a page yet, one that does not answer.
///
/// A file is named after the last word of the address, and after the period when one is asked for: `figures-this_month.json`,
/// `order-statistics.json`. In place of `.json` it ends in the status it answers with (`figures.404`, `overview.500`) or in
/// `.never`, which leaves the app waiting.
class AnswersFromAFolder extends Interceptor {
  AnswersFromAFolder(this.folder);

  final String folder;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final Uri asked = options.uri;
    final String word = asked.pathSegments.last;
    final String? period = asked.queryParameters['period'];

    for (final String name in <String>[
      if (period != null) '$word-$period',
      word,
    ]) {
      if (File('$folder/$name.never').existsSync()) return;

      final File written = File('$folder/$name.json');
      if (written.existsSync()) {
        return handler.resolve(Response<dynamic>(
          requestOptions: options,
          statusCode: HttpStatus.ok,
          data: jsonDecode(written.readAsStringSync()),
        ));
      }

      for (final int refusal in <int>[403, 404, 500]) {
        final File refused = File('$folder/$name.$refusal');
        if (!refused.existsSync()) continue;

        final String said = refused.readAsStringSync();
        final Response<dynamic> answer = Response<dynamic>(
          requestOptions: options,
          statusCode: refusal,
          data: said.isEmpty ? <String, dynamic>{} : jsonDecode(said),
        );
        return handler.reject(DioException(
          requestOptions: options,
          response: answer,
          type: DioExceptionType.badResponse,
        ));
      }
    }
    handler.next(options);
  }
}
