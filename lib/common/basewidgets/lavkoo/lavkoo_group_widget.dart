import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One subject of a page on its own pane: its name, what can be done with it beside the name, and the
/// facts under it.
class LavkooGroupWidget extends StatelessWidget {
  const LavkooGroupWidget({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return LavkooCardWidget(
      margin: margin,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title,
                        style: LavkooType.title
                            .copyWith(color: LavkooPalette.of(context).text)),
                  ),
                ),
                if (trailing != null) trailing!,
              ]),
            ),
            const SizedBox(height: 12),
            child,
          ]),
    );
  }
}

/// A fact and its name on one line: the name gives way, the fact never does.
class LavkooFactWidget extends StatelessWidget {
  const LavkooFactWidget({
    super.key,
    required this.name,
    this.value,
    this.valueWidget,
    this.isStrong = false,
    this.color,
  });

  final String name;
  final String? value;
  final Widget? valueWidget;

  /// The line everything above it adds up to.
  final bool isStrong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: valueWidget == null
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: <Widget>[
            Flexible(
              child: Text(name,
                  style: isStrong
                      ? LavkooType.words(15.5, FontWeight.w800, palette.text)
                      : LavkooType.words(
                          14, FontWeight.w500, palette.mutedText)),
            ),
            const SizedBox(width: 12),
            valueWidget ??
                Flexible(
                  child: LavkooFigureText(value ?? '',
                      maxLines: null,
                      align: TextAlign.end,
                      size: isStrong ? 24 : 16.5,
                      weight: isStrong ? 330 : 450,
                      color: color ?? palette.text),
                ),
          ]),
    );
  }
}
