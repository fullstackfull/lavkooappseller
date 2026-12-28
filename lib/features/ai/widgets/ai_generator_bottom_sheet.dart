import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/generate_title_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/image_analyze_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The two ways in which the helper gets an idea of the product: it looks at a picture, or it hears a few words.
class AiGeneratorBottomSheet extends StatelessWidget {
  const AiGeneratorBottomSheet(
      {super.key, required this.draft, required this.language});

  final ProductDraft draft;

  /// The place of the language the helper writes in, among those of the shop.
  final int language;

  Future<void> _begin(BuildContext context, Widget way) async {
    final bool? isBegun = await showLavkooSheet<bool>(context, (_) => way);
    if ((isBegun ?? false) && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String words(String key) => getTranslated(key, context)!;

    return LavkooSheetWidget(
      title: words('i_am_here_to_help_you'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('${words('hi_there')} ${words('ai_assistance_description')}',
              style: LavkooType.note
                  .copyWith(height: 1.6, color: palette.secondText)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: <Widget>[
              Expanded(
                child: _way(
                  context,
                  icon: Icons.photo_camera_outlined,
                  title: words('from_a_picture'),
                  note: words('ai_from_a_picture_note'),
                  onTap: () => _begin(context,
                      ImageAnalyzeBottomSheet(draft: draft, language: language)),
                ),
              ),
              Expanded(
                child: _way(
                  context,
                  icon: Icons.edit_outlined,
                  title: words('generate_product_name'),
                  note: words('enter_some_keywords_you_want_in_the_name'),
                  onTap: () => _begin(context,
                      GenerateTitleBottomSheet(draft: draft, language: language)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(words('ai_may_make_mistakes'),
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.mutedText)),
        ],
      ),
    );
  }

  Widget _way(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String note,
    required VoidCallback onTap,
  }) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: onTap,
      child: Column(children: <Widget>[
        LavkooNicheWidget(
          height: 132,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 34),
            child: Icon(icon, size: 38, color: palette.accent),
          ),
        ),
        const SizedBox(height: 12),
        Text(title,
            textAlign: TextAlign.center,
            style: LavkooType.words(15.5, FontWeight.w800, palette.text)),
        const SizedBox(height: 4),
        Text(note,
            textAlign: TextAlign.center,
            style: LavkooType.note
                .copyWith(height: 1.45, color: palette.mutedText)),
      ]),
    );
  }
}
