import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_cut.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// The one solid lit card of a page: what waits for the hand of whoever holds the phone. The whole card
/// is pressed, not only the button in its corner.
class LavkooLampCardWidget extends StatelessWidget {
  const LavkooLampCardWidget({
    super.key,
    required this.figure,
    required this.words,
    required this.onTap,
    this.note,
    this.icon = Icons.north_east_rounded,
    this.margin = EdgeInsets.zero,
    this.minHeight = 141,
  });

  final String figure;

  /// What the figure counts, so that figure and words are read as one sentence.
  final String words;
  final String? note;
  final IconData icon;
  final VoidCallback onTap;
  final EdgeInsetsGeometry margin;
  final double minHeight;

  static const double _button = 44;

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: margin,
      child: Semantics(
        button: true,
        label: lavkooSpoken(<String?>['$figure $words', note]),
        excludeSemantics: true,
        onTap: onTap,
        child: Stack(fit: StackFit.passthrough, children: <Widget>[
          LavkooPaneWidget(
            kind: LavkooPaneKind.lamp,
            corner: 26,
            cut: const LavkooCut(button: _button),
            onTap: onTap,
            padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 18, 14),
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(minHeight: minHeight - 22, minWidth: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: _button),
                    child: LavkooCountWidget(figure,
                        size: 62, weight: 200, color: LavkooLight.onSandLamp),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(words,
                          style: LavkooType.words(
                                  15.5, FontWeight.w800, LavkooLight.onSandLamp)
                              .copyWith(height: 1.3)),
                      if (note != null)
                        Text(note!,
                            style: LavkooType.note
                                .copyWith(color: const Color(0xFF2C3F2E))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: Transform.flip(
              flipX: isRtl,
              child: LavkooRoundButtonWidget(
                icon: icon,
                label: words,
                look: LavkooRoundLook.dark,
                size: _button,
                onTap: () {
                  LavkooOpening.touched(context);
                  onTap();
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
