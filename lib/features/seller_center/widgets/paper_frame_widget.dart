import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The picture of a paper, in the frame a card is held up to: empty with the two ways to fill it, then the
/// picture itself.
class PaperFrameWidget extends StatelessWidget {
  const PaperFrameWidget({
    super.key,
    required this.picked,
    required this.onPick,
    required this.onRemove,
  });

  final XFile? picked;
  final ValueChanged<ImageSource> onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final XFile? picked = this.picked;

    return AspectRatio(
      aspectRatio: 1.62,
      child: Stack(fit: StackFit.expand, children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ColoredBox(
            color: palette.fill,
            child: picked == null
                ? _ways(context)
                : Image.file(File(picked.path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                        child: Icon(Icons.task_outlined,
                            size: 44, color: palette.success))),
          ),
        ),
        IgnorePointer(child: CustomPaint(painter: _Corners(palette.accent))),
        if (picked != null) ...<Widget>[
          PositionedDirectional(
            top: 12,
            end: 12,
            child: LavkooRoundButtonWidget(
              icon: Icons.close_rounded,
              label: getTranslated('delete', context)!,
              onTap: onRemove,
            ),
          ),
          PositionedDirectional(
            start: 22,
            end: 22,
            bottom: 18,
            child: Text(picked.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.note.copyWith(
                    color: Colors.white,
                    shadows: const <Shadow>[
                      Shadow(blurRadius: 8, color: Color(0xDD000000))
                    ])),
          ),
        ],
      ]),
    );
  }

  Widget _ways(BuildContext context) => Center(
        child:
            Row(mainAxisSize: MainAxisSize.min, spacing: 30, children: <Widget>[
          for (final (ImageSource source, IconData icon, String name)
              in const <(ImageSource, IconData, String)>[
            (ImageSource.camera, Icons.photo_camera_outlined, 'camera'),
            (ImageSource.gallery, Icons.image_outlined, 'gallery'),
          ])
            MergeSemantics(
              child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                LavkooRoundButtonWidget(
                  icon: icon,
                  size: 64,
                  label: getTranslated(name, context)!,
                  onTap: () => onPick(source),
                ),
                const SizedBox(height: 8),
                ExcludeSemantics(
                  child: Text(getTranslated(name, context)!,
                      style: LavkooType.label
                          .copyWith(color: LavkooPalette.of(context).text)),
                ),
              ]),
            ),
        ]),
      );
}

/// The four corners of the frame.
class _Corners extends CustomPainter {
  const _Corners(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = color;
    const double arm = 26;
    const double corner = 20;
    final Path path = Path()
      ..moveTo(1.3, corner + arm)
      ..lineTo(1.3, corner)
      ..arcToPoint(const Offset(corner, 1.3),
          radius: const Radius.circular(corner))
      ..lineTo(corner + arm, 1.3);
    for (final (double x, double y) in const <(double, double)>[
      (1, 1),
      (-1, 1),
      (1, -1),
      (-1, -1)
    ]) {
      canvas
        ..save()
        ..translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0)
        ..scale(x, y)
        ..drawPath(path, line)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Corners old) => old.color != color;
}
