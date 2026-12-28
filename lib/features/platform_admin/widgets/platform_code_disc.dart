import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The two letters of a market in a round, where a shop would have its logo. A market that is not open yet is only
/// outlined.
class PlatformCodeDisc extends StatelessWidget {
  const PlatformCodeDisc(this.code,
      {super.key, this.isOpen = true, this.size = 46});

  final String code;
  final bool isOpen;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isOpen ? palette.text : null,
        shape: BoxShape.circle,
        border: isOpen ? null : Border.all(color: palette.strongBorder),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          // The name of the market always stands beside it.
          child: ExcludeSemantics(
            child: MediaQuery.withNoTextScaling(
              child: Text(code,
                  style: LavkooType.figure(size * .3,
                      weight: 600,
                      color: isOpen ? palette.surface : palette.secondText)),
            ),
          ),
        ),
      ),
    );
  }
}
