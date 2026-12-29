import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The two rings of the house, as faint as a watermark, behind what stands on a dark ground.
class LavkooMonogramWidget extends StatelessWidget {
  const LavkooMonogramWidget({super.key, this.width});

  final double? width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Opacity(
          opacity: .06,
          child: SvgPicture.asset('assets/svg/lavkoo-monogram-ivory.svg',
              width: width),
        ),
      );
}
