import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_generator_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_pen_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Lets the helper begin a new product, where the shop has one.
class HelperInvitationWidget extends StatelessWidget {
  const HelperInvitationWidget({super.key, required this.draft});

  final ProductDraft draft;

  @override
  Widget build(BuildContext context) {
    if (!HelperPenWidget.isOffered(context)) return const SizedBox.shrink();
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 12, 13),
      onTap: () => showLavkooSheet<void>(
          context,
          (_) => AiGeneratorBottomSheet(
              draft: draft, language: draft.languageOf(context))),
      child: Row(children: <Widget>[
        Icon(Icons.auto_awesome_rounded, size: 24, color: palette.accent),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated('the_helper_can_begin', context)!,
                  style: LavkooType.label.copyWith(color: palette.text)),
              Text(getTranslated('the_helper_can_begin_note', context)!,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: palette.mutedText),
      ]),
    );
  }
}
