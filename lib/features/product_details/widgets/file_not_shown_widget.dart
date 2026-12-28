import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Stands where a sound, a film or a document of a product would be and could not be opened: what is most often the
/// reason, and the way to try once more.
class FileNotShownWidget extends StatelessWidget {
  const FileNotShownWidget(this.title, {super.key, required this.again});

  final String title;
  final VoidCallback again;

  @override
  Widget build(BuildContext context) => LavkooEmptyWidget(
        scene: LavkooScene.candleOut,
        title: title,
        note: getTranslated('why_a_file_is_not_shown', context),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        action: OutlinedButton.icon(
          onPressed: again,
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: Text(getTranslated('retry', context)!),
        ),
      );
}
