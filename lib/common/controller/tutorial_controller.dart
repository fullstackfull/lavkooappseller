import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

class TutorialController extends ChangeNotifier {
  bool _isVisible = true;
  bool get isVisible => _isVisible;

  /// A list that gets shorter ends its scrolling while the page is being laid out, when nobody may be told yet.
  void setVisibility(bool isVisible, {bool isUpdate = true}) {
    _isVisible = isVisible;
    if (!isUpdate) return;

    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } else {
      notifyListeners();
    }
  }
}
