import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/domain/way_of_the_app.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What is agreed on and seldom read, two to a line on the bare page.
class SmallPrintOfWaysWidget extends StatelessWidget {
  const SmallPrintOfWaysWidget({super.key, required this.ways});

  final List<WayOfTheApp> ways;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) =>
          Wrap(children: <Widget>[
        for (final WayOfTheApp way in ways)
          SizedBox(
            width: room.maxWidth / 2,
            child: LavkooPressWidget(
              onTap: way.onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: LavkooShape.touch),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Row(spacing: 9, children: <Widget>[
                    Icon(way.icon, size: 19, color: palette.mutedText),
                    Expanded(
                      child: Text(way.word,
                          style: LavkooType.note.copyWith(
                              height: 1.35, color: palette.secondText)),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
