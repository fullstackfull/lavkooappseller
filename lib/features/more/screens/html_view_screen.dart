import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A text of the platform to be read in peace: a letter under the mark of the house, with the day it was last changed at its end.
class HtmlViewScreen extends StatelessWidget {
  final BusinessPageModel? page;
  const HtmlViewScreen({super.key, required this.page, this.under});

  /// What is done with the text, below it.
  final Widget? under;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String banner = page?.bannerFullUrl?.path ?? '';
    final DateTime? changed = DateTime.tryParse(page?.updatedAt ?? '');

    return Scaffold(
      appBar: CustomAppBarWidget(title: page?.title ?? ''),
      bottomNavigationBar: under,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        child: LavkooPaperWidget(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Center(child: LavkooLogoWidget(height: 28)),
                const SizedBox(height: 20),
                if (banner.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: AspectRatio(
                      aspectRatio: 3,
                      child: LavkooPhotoWidget(
                          url: banner,
                          corners: BorderRadius.circular(LavkooShape.inner)),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Divider(height: 1, color: palette.accent),
                  ),
                Directionality(
                  textDirection: _wayItIsRead(context),
                  child: Html(
                    data: page?.description ?? '',
                    onLinkTap: (String? address, _, __) {
                      if (address != null) openOutside(context, address);
                    },
                    style: _letters(palette),
                  ),
                ),
                if (changed != null) ...<Widget>[
                  const SizedBox(height: 22),
                  Divider(height: 1, color: palette.border),
                  const SizedBox(height: 12),
                  Text(
                      getTranslated('last_changed_on', context)!
                          .replaceAll('{day}', DayNames.day(context, changed)),
                      style: LavkooType.note.copyWith(
                          fontSize: 13, color: palette.mutedText)),
                ],
              ]),
        ),
      ),
    );
  }

  /// A text the platform wrote in one language only is read from its own side, whatever language the app speaks.
  TextDirection _wayItIsRead(BuildContext context) {
    final String text = page?.description ?? '';
    if (Bidi.stripHtmlIfNeeded(text).trim().isEmpty) {
      return Directionality.of(context);
    }

    return Bidi.detectRtlDirectionality(text, isHtml: true)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  /// The letters of the house for what the platform wrote in its editor.
  Map<String, Style> _letters(LavkooPalette palette) => <String, Style>{
        'body': Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            fontFamily: LavkooType.note.fontFamily,
            color: palette.text,
            fontSize: FontSize(16),
            lineHeight: const LineHeight(1.8)),
        for (final (String heading, double size) in const <(String, double)>[
          ('h1', 24),
          ('h2', 21),
          ('h3', 18),
          ('h4', 17),
        ])
          heading: Style(
              fontSize: FontSize(size),
              fontWeight: FontWeight.w800,
              margin: Margins.only(top: 22, bottom: 8),
              lineHeight: const LineHeight(1.35)),
        'p': Style(margin: Margins.only(bottom: 14)),
        'li': Style(margin: Margins.only(bottom: 6)),
        'a': Style(
            color: palette.primary, textDecoration: TextDecoration.underline),
      };
}
