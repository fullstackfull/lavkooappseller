import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The face of a delivery man, with a ring of light round it while he is out there working.
class RiderFaceWidget extends StatelessWidget {
  const RiderFaceWidget(
      {super.key,
      required this.name,
      required this.address,
      required this.isWorking,
      this.size = 60});

  final String name;
  final String? address;
  final bool isWorking;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AnimatedContainer(
      duration: LavkooMotion.of(context).duration,
      width: size,
      height: size,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isWorking ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
      ),
      child: DecoratedBox(
        decoration:
            BoxDecoration(shape: BoxShape.circle, color: palette.background),
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child:
              LavkooFaceWidget(name: name, address: address, size: size - 10),
        ),
      ),
    );
  }
}
