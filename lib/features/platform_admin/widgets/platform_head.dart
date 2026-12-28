import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// What the bar of the shell says while a page lies inside one of its parts: the name of that page instead of the part's own.
/// The page says it when it is seen and takes it back when it is not, so there is never a second bar under the first.
class PlatformHead extends ChangeNotifier {
  Object? _page;
  String? _title;
  bool _isOver = false;

  /// The name of the page inside, or null where the part itself is in front.
  String? get title => _title;

  void show(Object page, String title) {
    if (_page != page || _title != title) _set(page, title);
  }

  void leave(Object page) {
    if (_page == page) _set(null, null);
  }

  void _set(Object? page, String? title) {
    _page = page;
    _title = title;
    if (!_isOver) notifyListeners();
  }

  @override
  void dispose() {
    _isOver = true;
    super.dispose();
  }
}
