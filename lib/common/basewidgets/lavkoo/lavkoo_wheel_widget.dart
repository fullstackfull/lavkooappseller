import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Values that are turned with the thumb until the wanted one stands in the light: an hour, a month.
class LavkooWheelWidget extends StatefulWidget {
  const LavkooWheelWidget({
    super.key,
    required this.label,
    required this.values,
    required this.chosen,
    required this.onChosen,
    this.isRound = false,
    this.isOfWords = false,
    this.height = 208,
  });

  /// What is turned, for whoever cannot see it.
  final String label;
  final List<String> values;

  /// The place of the value in the light.
  final int chosen;
  final ValueChanged<int> onChosen;

  /// After the last value comes the first again, as the minutes of a clock do.
  final bool isRound;
  final bool isOfWords;
  final double height;

  @override
  State<LavkooWheelWidget> createState() => _LavkooWheelWidgetState();
}

class _LavkooWheelWidgetState extends State<LavkooWheelWidget> {
  static const double _step = 52;

  late final FixedExtentScrollController _wheel =
      FixedExtentScrollController(initialItem: widget.chosen);

  @override
  void didUpdateWidget(LavkooWheelWidget old) {
    super.didUpdateWidget(old);
    if (widget.chosen != _placeOf(_wheel.selectedItem)) _turnTo(widget.chosen);
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  int _placeOf(int item) => item % widget.values.length;

  bool _has(int place) =>
      widget.isRound || (place >= 0 && place < widget.values.length);

  void _turnTo(int item) => LavkooMotion.isReducedByDevice(context)
      ? _wheel.jumpToItem(item)
      : _wheel.animateToItem(item,
          duration: LavkooMotion.elegant.duration, curve: Curves.easeOutCubic);

  void _stopAt(int item) {
    LavkooHaptics.selection();
    widget.onChosen(_placeOf(item));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int before = widget.chosen - 1;
    final int after = widget.chosen + 1;
    final List<Widget> values = <Widget>[
      for (final String value in widget.values)
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                maxLines: 1,
                style: widget.isOfWords
                    ? LavkooType.words(19, FontWeight.w700, palette.text)
                    : LavkooType.figure(27, weight: 300, color: palette.text)),
          ),
        ),
    ];

    return Semantics(
      container: true,
      slider: true,
      excludeSemantics: true,
      label: widget.label,
      value: widget.values[widget.chosen],
      increasedValue: _has(after) ? widget.values[_placeOf(after)] : null,
      decreasedValue: _has(before) ? widget.values[_placeOf(before)] : null,
      onIncrease: _has(after) ? () => _turnTo(_wheel.selectedItem + 1) : null,
      onDecrease: _has(before) ? () => _turnTo(_wheel.selectedItem - 1) : null,
      child: SizedBox(
        height: widget.height,
        child: Stack(alignment: Alignment.center, children: <Widget>[
          Container(
            height: _step,
            decoration: BoxDecoration(
                color: palette.strongFill,
                borderRadius: BorderRadius.circular(_step / 2)),
          ),
          ListWheelScrollView.useDelegate(
            controller: _wheel,
            itemExtent: _step,
            diameterRatio: 1.7,
            overAndUnderCenterOpacity: .42,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: _stopAt,
            childDelegate: widget.isRound
                ? ListWheelChildLoopingListDelegate(children: values)
                : ListWheelChildListDelegate(children: values),
          ),
        ]),
      ),
    );
  }
}
