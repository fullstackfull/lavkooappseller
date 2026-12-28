import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One product in a list: its photograph in a small niche, what it is called, a word about it, and at the
/// end of the row its figure.
class LavkooProductRowWidget extends StatelessWidget {
  const LavkooProductRowWidget({
    super.key,
    required this.url,
    required this.name,
    this.brand,
    this.note,
    this.warning,
    this.figure,
    this.underFigure,
    this.trailing,
    this.onTap,
    this.isOpening = false,
    this.isFigureUnderTheWords = false,
    this.travels,
    this.padding = const EdgeInsetsDirectional.fromSTEB(14, 10, 16, 10),
  });

  final String url;
  final String? name;
  final String? brand;
  final String? note;

  /// What needs a hand about it: that it runs out, that it was refused.
  final String? warning;

  /// An amount or a count, as it is written.
  final String? figure;

  /// A line of its days, its price before.
  final Widget? underFigure;

  /// A mark or a button after everything else.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Its page is being read.
  final bool isOpening;

  /// Where a button takes the end of the row, the figure stands under the words and leaves them their width.
  final bool isFigureUnderTheWords;

  /// What names its photograph on the page it opens, where it flies to.
  final Object? travels;
  final EdgeInsetsGeometry padding;

  List<Widget>? get _before =>
      underFigure == null ? null : <Widget>[underFigure!];

  Widget _figure(LavkooPalette palette) =>
      LavkooFigureText(figure!, size: 17, weight: 450, color: palette.text);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: Row(children: <Widget>[
            LavkooPhotoWidget.arched(url: url, travels: travels),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LavkooProductNameWidget(name: name, brand: brand),
                  if (note != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(note!,
                          style: LavkooType.note
                              .copyWith(color: palette.mutedText)),
                    ),
                  if (warning != null)
                    Text(warning!,
                        style: LavkooType.small
                            .copyWith(height: 1.4, color: palette.warning)),
                  if (isFigureUnderTheWords && figure != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[_figure(palette), ...?_before],
                      ),
                    ),
                ],
              ),
            ),
            if (!isFigureUnderTheWords &&
                (figure != null || isOpening || underFigure != null))
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 8,
                  children: <Widget>[
                    if (isOpening)
                      const LavkooBusyMarkWidget(size: 22)
                    else if (figure != null)
                      _figure(palette),
                    ...?_before,
                  ],
                ),
              ),
            if (trailing != null)
              Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: trailing),
          ]),
        ),
      ),
    );
  }
}
