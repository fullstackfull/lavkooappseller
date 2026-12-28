import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_seal_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How a request stands, pressed into the wax of its letter: no seal while it is still being written, sand while the platform reads it,
/// emerald where the right was given and rose where it was not.
class SealOfAClaimWidget extends StatelessWidget {
  const SealOfAClaimWidget({super.key, required this.status});

  /// Of the request, or nothing where none was written yet.
  final String? status;

  static const double size = 52;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (Color? wax, IconData sign) = switch (status) {
      'submitted' || 'under_review' => (
          palette.accent,
          Icons.hourglass_top_rounded
        ),
      'approved' => (palette.successMark, Icons.check_rounded),
      'rejected' || 'revoked' => (palette.errorMark, Icons.close_rounded),
      'expired' => (palette.mutedText, Icons.history_rounded),
      'draft' => (null, Icons.edit_outlined),
      _ => (null, Icons.add_rounded),
    };

    return LavkooSealWidget(
        key: ValueKey<String?>(status),
        wax: wax,
        size: size,
        child: Icon(sign));
  }
}
