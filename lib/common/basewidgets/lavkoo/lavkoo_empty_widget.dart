import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A page or a part of it that has nothing to show yet: what will stand here and what brings it.
class LavkooEmptyWidget extends StatelessWidget {
  const LavkooEmptyWidget({
    super.key,
    required this.scene,
    required this.title,
    this.note,
    this.action,
    this.sceneSize = 156,
    this.padding = const EdgeInsets.fromLTRB(32, 24, 32, 40),
  });

  final LavkooScene scene;
  final String title;
  final String? note;
  final Widget? action;

  /// Smaller where only a part of a page is empty.
  final double sceneSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          LavkooSceneWidget(scene, size: sceneSize),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: LavkooType.words(18, FontWeight.w800, palette.text)
                  .copyWith(height: 1.35)),
          if (note?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(note!,
                    textAlign: TextAlign.center,
                    style:
                        LavkooType.words(14, FontWeight.w500, palette.mutedText)
                            .copyWith(height: 1.6)),
              ),
            ),
          if (action != null)
            Padding(padding: const EdgeInsets.only(top: 18), child: action),
        ]),
      ),
    );
  }
}
