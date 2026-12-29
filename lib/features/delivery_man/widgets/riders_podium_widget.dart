import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_face_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/top_delivery_man_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The three who delivered the most, on the steps they earned: the first stands highest, in the light.
class RidersPodiumWidget extends StatelessWidget {
  const RidersPodiumWidget({super.key, required this.riders});

  /// As the server ranks them, of whom the first three are drawn.
  final List<DeliveryMan> riders;

  static const List<double> _steps = <double>[112, 78, 54];

  @override
  Widget build(BuildContext context) {
    final List<(int, DeliveryMan)> best = riders.take(3).indexed.toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: <Widget>[
        // The second to one side of the first, the third to the other.
        for (final (int at, DeliveryMan rider) in <(int, DeliveryMan)>[
          if (best.length > 1) best[1],
          best[0],
          if (best.length > 2) best[2],
        ])
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: _Step(rider: rider, place: at + 1, height: _steps[at]),
            ),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.rider, required this.place, required this.height});

  final DeliveryMan rider;
  final int place;
  final double height;

  bool get _isFirst => place == 1;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: () => openRider(context, rider),
      label: '$place ${rider.fullName}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          RiderFaceWidget(
              name: rider.fullName,
              address: rider.imageFullUrl?.path,
              isWorking: _isFirst,
              size: _isFirst ? 86 : 64),
          const SizedBox(height: 8),
          LavkooNameText(rider.fName ?? '',
              maxLines: 1,
              style: LavkooType.label
                  .copyWith(fontSize: _isFirst ? 16 : 14, color: palette.text)),
          if (rider.stars case final double stars)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: LavkooStarsWidget(rating: stars, size: 13),
            ),
          const SizedBox(height: 10),
          _stone(context, palette),
        ],
      ),
    );
  }

  Widget _stone(BuildContext context, LavkooPalette palette) => LavkooGrown(
        data: rider.deliveredOrderCount ?? 0,
        painted: (LavkooGrowth grown) => _Stone(
          grown: grown,
          place: place,
          face: _isFirst ? null : palette.strongFill,
          edge: palette.strongBorder,
        ),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('${rider.deliveredOrderCount ?? 0}',
                    style: LavkooType.figure(_isFirst ? 34 : 24,
                        weight: _isFirst ? 500 : 400,
                        color:
                            _isFirst ? LavkooLight.onSandLamp : palette.text)),
                if (_isFirst)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(getTranslated('order_deliver', context)!,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: LavkooType.small.copyWith(
                            height: 1.25, color: LavkooLight.onSandLamp)),
                  ),
              ],
            ),
          ),
        ),
      );
}

/// A step of the podium, which rises to its height once.
class _Stone extends CustomPainter {
  _Stone(
      {required this.grown,
      required this.place,
      required this.face,
      required this.edge})
      : super(repaint: grown.way);

  final LavkooGrowth grown;

  /// Which of them it is, for they rise one after the other.
  final int place;

  /// Nothing for the first step, which is lit.
  final Color? face;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final double height = size.height * grown.of(place);
    final Rect stone =
        Rect.fromLTWH(0, size.height - height, size.width, height);
    final RRect cut = RRect.fromRectAndCorners(stone,
        topLeft: const Radius.circular(16),
        topRight: const Radius.circular(16),
        bottomLeft: const Radius.circular(6),
        bottomRight: const Radius.circular(6));
    final Paint fill = Paint();
    if (face == null) {
      fill.shader =
          LavkooLight.lampOf(LavkooLight.sandLamp).createShader(stone);
    } else {
      fill.color = face!;
    }
    canvas.drawRRect(cut, fill);
    if (face != null) {
      canvas.drawRRect(
          cut,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = edge);
    }
  }

  @override
  bool shouldRepaint(_Stone old) =>
      old.grown != grown || old.face != face || old.edge != edge;
}
