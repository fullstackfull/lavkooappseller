import 'dart:async';

import 'package:flutter/material.dart';

/// What a finger reads on a chart just now.
@immutable
class LavkooReading {
  const LavkooReading(
      {required this.place, required this.onChosen, required this.onLetGo});

  /// The bar under the finger, or null while the whole is shown.
  final int? place;

  /// For the chart: a bar was touched, and the finger has left.
  final ValueChanged<int> onChosen;
  final VoidCallback onLetGo;

  bool get isUnderFinger => place != null;
}

/// A chart and the figure over it, that tells one bar while a finger reads it and the whole again a
/// moment after the finger has left.
class LavkooReadingWidget extends StatefulWidget {
  const LavkooReadingWidget({super.key, required this.builder});

  final Widget Function(BuildContext context, LavkooReading reading) builder;

  static const Duration stays = Duration(milliseconds: 1100);

  @override
  State<LavkooReadingWidget> createState() => _LavkooReadingWidgetState();
}

class _LavkooReadingWidgetState extends State<LavkooReadingWidget> {
  int? _place;
  Timer? _wayBack;

  void _choose(int place) {
    _wayBack?.cancel();
    setState(() => _place = place);
  }

  void _letGo() {
    _wayBack?.cancel();
    _wayBack = Timer(LavkooReadingWidget.stays, () {
      setState(() => _place = null);
    });
  }

  @override
  void dispose() {
    _wayBack?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context,
      LavkooReading(place: _place, onChosen: _choose, onLetGo: _letGo));
}
