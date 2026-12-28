import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/di_container.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Which of the two ways the rows of a list have been swiped on this phone.
abstract final class LavkooSwipesLearnt {
  static final ValueNotifier<int> _learnt = ValueNotifier<int>(0);

  static String _key(String list, bool isTowardsEnd) =>
      'swiped_${list}_${isTowardsEnd ? 'towards_end' : 'towards_start'}';

  static SharedPreferences? get _kept =>
      sl.isRegistered<SharedPreferences>() ? sl<SharedPreferences>() : null;

  static bool areBoth(String list) =>
      (_kept?.getBool(_key(list, true)) ?? false) &&
      (_kept?.getBool(_key(list, false)) ?? false);

  static void add(String list, {required bool isTowardsEnd}) {
    final SharedPreferences? kept = _kept;
    final String key = _key(list, isTowardsEnd);
    if (kept == null || kept.getBool(key) == true) return;
    kept.setBool(key, true);
    _learnt.value++;
  }
}

/// The sentence over a list whose rows are swiped: it names what each way does, and leaves for good once
/// both have been used.
class LavkooSwipeHintWidget extends StatelessWidget {
  const LavkooSwipeHintWidget({
    super.key,
    required this.list,
    required this.words,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 12),
  });

  /// The list the rows belong to, as in [LavkooSwipeRowWidget.list].
  final String list;
  final String words;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: LavkooSwipesLearnt._learnt,
        builder: (BuildContext context, _, Widget? sentence) => AnimatedSize(
          duration: LavkooMotion.of(context).duration,
          alignment: Alignment.topCenter,
          child: LavkooSwipesLearnt.areBoth(list)
              ? const SizedBox(width: double.infinity)
              : sentence,
        ),
        child: Padding(
          padding: padding,
          child: Row(children: <Widget>[
            Icon(Icons.swap_horiz_rounded,
                size: 20, color: LavkooPalette.of(context).warning),
            const SizedBox(width: 10),
            Expanded(
              child: Text(words,
                  style: LavkooType.note.copyWith(
                      height: 1.45,
                      color: LavkooPalette.of(context).secondText)),
            ),
          ]),
        ),
      );
}
