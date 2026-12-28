import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/figure_field_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A count that is typed, or changed one by one with a button at each side of it.
class CountFieldWidget extends StatelessWidget {
  const CountFieldWidget(
      {super.key, required this.controller, this.least = 1, this.edge});

  final TextEditingController controller;
  final int least;

  /// Around the number, while something is wrong with it.
  final Color? edge;

  static const double _width = 86;

  int get _count => int.tryParse(controller.text) ?? least;

  void _set(int count) {
    count == least ? LavkooHaptics.threshold() : LavkooHaptics.selection();
    controller.text = '$count';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, _) =>
            Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: <Widget>[
          LavkooRoundButtonWidget(
            icon: Icons.remove_rounded,
            label: getTranslated('decrease', context)!,
            size: LavkooShape.touch,
            onTap: _count > least ? () => _set(_count - 1) : null,
          ),
          SizedBox(
            width: _width,
            child: FigureFieldWidget(
              controller: controller,
              onChanged: (_) {},
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
              edge: edge,
              size: 24,
            ),
          ),
          LavkooRoundButtonWidget(
            icon: Icons.add_rounded,
            label: getTranslated('increase', context)!,
            size: LavkooShape.touch,
            onTap: () => _set(_count + 1),
          ),
        ]),
      );
}
