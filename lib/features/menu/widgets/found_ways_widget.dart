import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/domain/way_of_the_app.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What answers to the word typed on the "more" page, each way with the drawer it lies in.
class FoundWaysWidget extends StatelessWidget {
  const FoundWaysWidget({super.key, required this.typed, required this.ways});

  final String typed;

  /// The ways by the name of their drawer, which is a word of the language files.
  final Map<String, List<WayOfTheApp>> ways;

  @override
  Widget build(BuildContext context) {
    final List<(String, WayOfTheApp)> found = <(String, WayOfTheApp)>[
      for (final MapEntry<String, List<WayOfTheApp>> drawer in ways.entries)
        for (final WayOfTheApp way in drawer.value)
          if (way.isMeantBy(typed)) (drawer.key, way),
    ];

    if (found.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.searchNone,
        title: getTranslated('nothing_of_this_name', context)!,
        note: getTranslated('nothing_of_this_name_help', context),
      );
    }

    return LavkooRowsWidget(children: <Widget>[
      for (final (String drawer, WayOfTheApp way) in found)
        LavkooRowWidget(
          icon: way.icon,
          title: way.word,
          note: getTranslated(drawer, context),
          onTap: way.onTap,
        ),
    ]);
  }
}
