import 'package:flutter/material.dart';

/// The small ring on whatever was touched, while its answer is on the way. A page or a list that is read waits with its
/// bones instead.
class LavkooBusyMarkWidget extends StatelessWidget {
  const LavkooBusyMarkWidget({super.key, this.size = 20, this.color});

  final double size;

  /// Else as the button it stands on writes.
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(
            strokeWidth: size / 9, color: color ?? IconTheme.of(context).color),
      );
}
