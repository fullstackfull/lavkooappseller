import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_cut.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

/// The pane that leads a page: its first figure and the chart that belongs to it. One to a page.
/// Everything inside wears the colours of the night, by day as well.
class LavkooStageWidget extends StatelessWidget {
  const LavkooStageWidget({
    super.key,
    required this.child,
    this.buttons = const <Widget>[],
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.litBy,
    this.sweptBy,
  });

  final Widget child;

  /// Round buttons that lie in the upper corner, which is cut out for them. The first lies outermost.
  final List<Widget> buttons;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Object? litBy;
  final Object? sweptBy;

  static const double _button = 48;

  @override
  Widget build(BuildContext context) {
    final LavkooCut? cut = buttons.isEmpty
        ? null
        : LavkooCut(buttons: buttons.length, button: _button);

    final Widget stage = LavkooPaneWidget(
      kind: LavkooPaneKind.stage,
      corner: LavkooShape.stage,
      cut: cut,
      onTap: onTap,
      padding: EdgeInsets.zero,
      litBy: litBy,
      sweptBy: sweptBy,
      child: Theme(
        data:
            lavkooTheme(Brightness.dark, languageCode: LavkooType.languageCode),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: LavkooPalette.dark.text),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    return Padding(
      padding: margin,
      child: cut == null
          ? stage
          : Stack(children: <Widget>[
              stage,
              PositionedDirectional(
                top: 0,
                end: 0,
                child: Row(
                  spacing: cut.gap,
                  children: <Widget>[
                    for (final Widget button in buttons.reversed)
                      SizedBox.square(dimension: _button, child: button),
                  ],
                ),
              ),
            ]),
    );
  }
}
