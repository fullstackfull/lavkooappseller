import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Sends the forms that carry files. A phone that reaches nobody gives an answer here as every other request does: thrown instead, it left the
/// button that was pressed turning for as long as the page stood.
abstract final class Upload {
  /// The status of a form that reached nobody. No server of ours answers with it.
  static const int unreachable = 599;

  static Future<http.StreamedResponse> send(
      http.MultipartRequest request) async {
    try {
      return await request.send();
    } on http.ClientException {
      return _nobody(request);
    } on IOException {
      return _nobody(request);
    } on TimeoutException {
      return _nobody(request);
    }
  }

  static http.StreamedResponse _nobody(http.MultipartRequest request) =>
      http.StreamedResponse(const Stream<List<int>>.empty(), unreachable,
          request: request);
}
