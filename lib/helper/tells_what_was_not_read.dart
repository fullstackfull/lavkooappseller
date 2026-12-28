import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';

/// Remembers why a part of a page could not be read: an answer that never came is not an empty list or a balance of zero,
/// and the page says so in its place.
mixin TellsWhatWasNotRead on ChangeNotifier {
  final Map<String, String> _whyNot = <String, String>{};

  String? whyNotRead([String part = '']) => _whyNot[part];

  void readsAgain([String part = '']) {
    // Asked for by a page that is just being built, at times.
    if (_whyNot.remove(part) != null) Future<void>.microtask(notifyListeners);
  }

  void wasNotRead(ApiResponse answer, [String part = '']) {
    ApiChecker.checkApi(answer);

    final BuildContext? context = Get.context;
    if (context != null && context.mounted) {
      _whyNot[part] = ApiChecker.wordsOf(answer, context) ?? '';
    }
  }
}
