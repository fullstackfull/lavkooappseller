import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What the bones are the bones of.
enum LavkooBones {
  /// A pane, whatever is on it.
  pane,

  /// A row of a list: an arched picture, two lines, an amount.
  row,

  /// Niches of a shelf, three beside each other.
  niches,

  /// The figure that leads a page, and the bars under it.
  stage,
}

/// The shape of what is still on its way, so the page does not jump when it arrives.
class LavkooBonesWidget extends StatelessWidget {
  const LavkooBonesWidget({
    super.key,
    this.height = 72,
    this.count = 1,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.of = LavkooBones.pane,
  });

  final double height;
  final int count;
  final EdgeInsetsGeometry padding;
  final LavkooBones of;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Shimmer.fromColors(
          enabled: !LavkooMotion.isReducedByDevice(context),
          period: const Duration(milliseconds: 1700),
          baseColor: palette.strongFill,
          highlightColor: palette.fill,
          child: Column(spacing: 12, children: <Widget>[
            for (int index = 0; index < count; index++) _shape(),
          ]),
        ),
      ),
    );
  }

  Widget _shape() => switch (of) {
        LavkooBones.pane => _Bone(height: height),
        LavkooBones.row => SizedBox(height: height, child: const _RowBones()),
        LavkooBones.niches => Row(spacing: 10, children: <Widget>[
            for (int index = 0; index < 3; index++)
              Expanded(child: _Bone(height: height, isArched: true)),
          ]),
        LavkooBones.stage => _StageBones(height: height),
      };
}

class _Bone extends StatelessWidget {
  const _Bone({this.width, required this.height, this.isArched = false});

  final double? width;
  final double height;
  final bool isArched;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: isArched
              ? BorderRadius.vertical(
                  top: Radius.circular(height / 2),
                  bottom: const Radius.circular(18))
              : BorderRadius.circular(
                  height < 40 ? height / 2 : LavkooShape.card),
        ),
      );
}

class _RowBones extends StatelessWidget {
  const _RowBones();

  @override
  Widget build(BuildContext context) {
    return const Row(children: <Widget>[
      _Bone(width: 58, height: 58, isArched: true),
      SizedBox(width: 14),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 9,
          children: <Widget>[
            FractionallySizedBox(widthFactor: .78, child: _Bone(height: 13)),
            FractionallySizedBox(widthFactor: .46, child: _Bone(height: 11)),
          ],
        ),
      ),
      SizedBox(width: 14),
      _Bone(width: 62, height: 16),
    ]);
  }
}

class _StageBones extends StatelessWidget {
  const _StageBones({required this.height});

  final double height;

  static const List<double> _bars = <double>[
    .5, .72, .44, .6, .86, .52, .66, .4, .78, .58, .9, .7, //
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _Bone(width: 92, height: 13),
          const SizedBox(height: 14),
          const _Bone(width: 210, height: 39),
          const SizedBox(height: 22),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 7,
              children: <Widget>[
                for (final double bar in _bars)
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: bar,
                      child: Container(
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
