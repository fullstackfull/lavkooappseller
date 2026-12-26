import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/generate_title_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

import 'image_analyze_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';


class AiGeneratorBottomSheet extends StatelessWidget {
  final List<Language>? languageList;
  final TabController? tabController;
  final List<TextEditingController>? nameControllerList;
  final List<TextEditingController>? descriptionControllerList;
  const AiGeneratorBottomSheet({super.key, this.languageList, this.tabController, this.nameControllerList, this.descriptionControllerList});

  @override
  Widget build(BuildContext context) {
    String words(String key) => getTranslated(key, context) ?? '';
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: words('i_am_here_to_help_you'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${words('hi_there')} ${words('ai_assistance_description')}', style: robotoRegular.copyWith(height: 1.6, color: palette.mutedText)),
        const SizedBox(height: 18),
        _way(
          palette,
          icon: Icons.add_a_photo_outlined,
          title: words('upload_image'),
          note: words('ai_from_a_picture_note'),
          onTap: () => showLavkooSheet<void>(context, (_) => ImageAnalyzeBottomSheet(
            languageList: languageList,
            tabController: tabController,
            nameControllerList: nameControllerList,
            descriptionControllerList: descriptionControllerList,
          )),
        ),
        const SizedBox(height: 12),
        _way(
          palette,
          icon: Icons.title_rounded,
          title: words('generate_product_name'),
          note: words('enter_some_keywords_you_want_in_the_name'),
          onTap: () => showLavkooSheet<void>(context, (_) => GenerateTitleBottomSheet(
            languageList: languageList,
            tabController: tabController,
            nameControllerList: nameControllerList,
          )),
        ),
        const SizedBox(height: 16),
        Text(words('ai_may_make_mistakes'), style: robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText)),
      ]),
    );
  }

  Widget _way(LavkooPalette palette, {required IconData icon, required String title, required String note, required VoidCallback onTap}) {
    return LavkooCardWidget(
      corner: LavkooShape.inner,
      onTap: onTap,
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: palette.accent.withValues(alpha: .2), shape: BoxShape.circle),
          child: Icon(icon, size: 23, color: palette.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
            const SizedBox(height: 2),
            Text(note, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText)),
          ]),
        ),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right_rounded, color: palette.mutedText),
      ]),
    );
  }
}
