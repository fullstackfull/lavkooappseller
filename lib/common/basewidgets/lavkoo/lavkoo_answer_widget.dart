import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the server said to something that mattered: a scene, a sentence, and the way on. The hand feels
/// it once, when it appears.
class LavkooAnswerWidget extends StatefulWidget {
  /// It is done. The two rings close, unless [strip] tells the thing itself: a parcel that is packed, a
  /// door that opens.
  const LavkooAnswerWidget.done({
    super.key,
    required this.title,
    this.note,
    this.action,
    this.strip = LavkooStrip.ringsLink,
  }) : isDone = true;

  /// It was refused or did not get there, and [note] says why.
  const LavkooAnswerWidget.refused({
    super.key,
    required this.title,
    this.note,
    this.action,
  })  : strip = null,
        isDone = false;

  final String title;
  final String? note;
  final Widget? action;
  final LavkooStrip? strip;
  final bool isDone;

  @override
  State<LavkooAnswerWidget> createState() => _LavkooAnswerWidgetState();
}

class _LavkooAnswerWidgetState extends State<LavkooAnswerWidget> {
  @override
  void initState() {
    super.initState();
    widget.isDone ? LavkooHaptics.success() : LavkooHaptics.error();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooStrip? strip = widget.strip;

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      if (strip == null)
        const LavkooSceneWidget(LavkooScene.ringsApart, size: 140)
      else
        LavkooSceneLight(
            size: 160, child: LavkooStripWidget(strip, height: 104)),
      const SizedBox(height: 8),
      Semantics(
        liveRegion: true,
        container: true,
        label: lavkooSpoken(<String?>[widget.title, widget.note]),
        excludeSemantics: true,
        child: Column(children: <Widget>[
          Text(widget.title,
              textAlign: TextAlign.center,
              style: LavkooType.words(20, FontWeight.w800,
                      widget.isDone ? palette.text : palette.error)
                  .copyWith(height: 1.3)),
          if (widget.note?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(widget.note!,
                  textAlign: TextAlign.center,
                  style:
                      LavkooType.words(14, FontWeight.w500, palette.secondText)
                          .copyWith(height: 1.55)),
            ),
        ]),
      ),
      if (widget.action != null)
        Padding(padding: const EdgeInsets.only(top: 18), child: widget.action),
    ]);
  }
}
