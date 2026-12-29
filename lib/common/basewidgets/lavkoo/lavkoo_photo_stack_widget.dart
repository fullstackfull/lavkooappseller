import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What is in an order or a parcel, as photographs laid over each other. How many more there are is
/// written on the last one. It says nothing to a screen reader: the words beside it count the pieces.
class LavkooPhotoStackWidget extends StatelessWidget {
  const LavkooPhotoStackWidget({
    super.key,
    required this.urls,
    this.count,
    this.shown = 3,
    this.size = 44,
  });

  final List<String> urls;

  /// How many there are, where [urls] holds only the first of them.
  final int? count;

  /// How many photographs are laid out at most.
  final int shown;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<String> laid = urls.take(shown).toList();
    final int more = math.max(count ?? 0, urls.length) - laid.length;
    final double step = size * .64;
    final int places = laid.length + (more > 0 ? 1 : 0);
    if (places == 0) return const SizedBox.shrink();

    Widget round(Widget child) => Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2),
          decoration:
              BoxDecoration(color: palette.surface, shape: BoxShape.circle),
          child: child,
        );

    return ExcludeSemantics(
      child: SizedBox(
        width: size + step * (places - 1),
        height: size,
        child: Stack(children: <Widget>[
          if (more > 0)
            PositionedDirectional(
              start: step * laid.length,
              child: round(
                Container(
                  alignment: Alignment.center,
                  // In the middle of what the photograph before it leaves free.
                  padding: EdgeInsetsDirectional.only(
                      start: laid.isEmpty ? 0 : size - step),
                  decoration: BoxDecoration(
                      color: palette.surfaceAlt, shape: BoxShape.circle),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('+$more',
                        textDirection: TextDirection.ltr,
                        style: LavkooType.figure(13,
                            weight: 600, color: palette.text)),
                  ),
                ),
              ),
            ),
          for (final (int index, String url) in laid.indexed.toList().reversed)
            PositionedDirectional(
              start: step * index,
              child: round(LavkooPhotoWidget(
                  url: url,
                  width: size,
                  height: size,
                  corners: BorderRadius.circular(size))),
            ),
        ]),
      ),
    );
  }
}
