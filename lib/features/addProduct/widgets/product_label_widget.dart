import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_pen_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The label of the product: its name and its description in every language of the shop, written straight on the paper, and
/// its code over the bars that will be printed.
class ProductLabelWidget extends StatelessWidget {
  const ProductLabelWidget({
    super.key,
    required this.draft,
    required this.language,
    required this.onLanguage,
    required this.at,
  });

  final ProductDraft draft;

  /// The place of the language that is being written.
  final int language;
  final ValueChanged<int> onLanguage;
  final PlaceOfPart at;

  static const int _longestCode = 20;

  @override
  Widget build(BuildContext context) => LavkooPaperWidget(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (draft.languages.length > 1) ...<Widget>[
                    LavkooSegmentsWidget<int>(
                      segments: <int, String>{
                        for (final (int place, Language language)
                            in draft.languages.indexed)
                          place: ServedWords.ofLanguage(
                              language.name ?? '', context),
                      },
                      chosen: language,
                      onChosen: onLanguage,
                    ),
                    const SizedBox(height: 18),
                  ],
                  if (language <
                      draft.form.titleControllerList.length) ...<Widget>[
                    at(ProductPart.name, _name(context)),
                    const SizedBox(height: 20),
                    at(ProductPart.description, _description(context)),
                  ],
                ],
              ),
            ),
            LavkooDottedLineWidget(
                color: LavkooPalette.of(context).strongBorder),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
              child: at(ProductPart.code, _code(context)),
            ),
          ],
        ),
      );

  String get _locale => draft.languages[language].code ?? '';

  /// A name in Latin letters keeps its full stop at its own end, in the Arabic words of the product too.
  TextDirection _directionOf(String written) => intl.Bidi.startsWithLtr(written)
      ? TextDirection.ltr
      : intl.Bidi.startsWithRtl(written)
          ? TextDirection.rtl
          : PlatformLanguages.directionOf(_locale);

  Widget _name(BuildContext context) {
    final TextEditingController name = draft.form.titleControllerList[language];

    return HelperPenWidget<String>(
      about: getTranslated('product_name', context)!,
      whyNot: _whyNotYet(context),
      ask: () => draft.helper
          .generateTitle(title: name.text.trim(), langCode: _locale),
      facts: (String suggestion) => <SuggestedFact>[
        (name: null, words: suggestion),
      ],
      onTake: (String suggestion) => name.text = suggestion,
      head: _written(
        context,
        part: ProductPart.name,
        label: 'product_name',
        texts: draft.form.titleControllerList,
        style: LavkooType.words(
            21, FontWeight.w800, LavkooPalette.of(context).text),
        action: TextInputAction.next,
      ),
    );
  }

  Widget _description(BuildContext context) {
    final TextEditingController description =
        draft.form.descriptionControllerList[language];

    return HelperPenWidget<String>(
      about: getTranslated('product_description', context)!,
      whyNot: _whyNotYet(context),
      asksAtOnce: draft.chaptersAskTheHelper && description.text.isEmpty,
      ask: () => draft.helper.generateDescription(
          title: draft.form.titleControllerList[language].text.trim(),
          langCode: _locale),
      facts: (String suggestion) => <SuggestedFact>[
        (name: null, words: suggestion),
      ],
      onTake: (String suggestion) => description.text = suggestion,
      head: _written(
        context,
        part: ProductPart.description,
        label: 'product_description',
        texts: draft.form.descriptionControllerList,
        style: LavkooType.words(
                15, FontWeight.w500, LavkooPalette.of(context).text)
            .copyWith(height: 1.55),
        lines: 3,
      ),
    );
  }

  /// The helper writes from the name.
  String? _whyNotYet(BuildContext context) =>
      draft.form.titleControllerList[language].text.trim().isEmpty
          ? getTranslated('product_name_required', context)
          : null;

  Widget _written(
    BuildContext context, {
    required ProductPart part,
    required String label,
    required List<TextEditingController> texts,
    required TextStyle style,
    int lines = 1,
    TextInputAction? action,
  }) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isFaulty = draft.fault(part, context) != null;
    final Iterable<int> empty = draft.emptyLanguagesOf(texts);
    final bool isEmptyHere = empty.contains(language);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(getTranslated(label, context)!,
            style: LavkooType.small.copyWith(color: palette.mutedText)),
        TextField(
          key: ValueKey<String>('$label $language'),
          controller: texts[language],
          minLines: lines,
          maxLines: null,
          textInputAction: action,
          keyboardType: action == null ? TextInputType.multiline : null,
          textCapitalization: TextCapitalization.sentences,
          textDirection: _directionOf(texts[language].text),
          style: style,
          cursorColor: palette.accent,
          decoration: InputDecoration(
            isDense: true,
            filled: false,
            contentPadding: const EdgeInsets.symmetric(vertical: 9),
            enabledBorder: _line(
                isFaulty && isEmptyHere ? palette.error : palette.strongBorder,
                1),
            focusedBorder: _line(palette.accent, 1.8),
          ),
        ),
        if (isFaulty)
          LavkooFaultWidget(isEmptyHere
              ? draft.fault(part, context)!
              : '${getTranslated('still_missing_in', context)}: ${listed(context, <String>[
                      for (final int place in empty)
                        ServedWords.ofLanguage(
                            draft.languages[place].name ?? '', context),
                    ])}'),
      ],
    );
  }

  static UnderlineInputBorder _line(Color color, double width) =>
      UnderlineInputBorder(borderSide: BorderSide(color: color, width: width));

  Widget _code(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextEditingController code = draft.form.productCode;
    final String? fault = draft.fault(ProductPart.code, context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          SizedBox(
            width: 76,
            height: 44,
            child: code.text.isEmpty
                ? null
                : ExcludeSemantics(
                    child: BarcodeWidget(
                      barcode: Barcode.code128(),
                      data: code.text,
                      drawText: false,
                      color: palette.text,
                      errorBuilder: (_, __) => const SizedBox.shrink(),
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: code,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                LengthLimitingTextInputFormatter(_longestCode),
              ],
              style: LavkooType.figure(20, color: palette.text)
                  .copyWith(letterSpacing: 1.4),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                labelText: getTranslated('product_code_sku', context),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                enabledBorder: _line(
                    fault == null ? palette.strongBorder : palette.error, 1),
                focusedBorder: _line(palette.accent, 1.8),
              ),
            ),
          ),
          const SizedBox(width: 8),
          LavkooIconButtonWidget(
            icon: Icons.refresh_rounded,
            label: getTranslated('generate_code', context)!,
            onTap: () => code.text = ProductHelper.generateSKU(),
          ),
        ]),
        if (fault != null) LavkooFaultWidget(fault),
      ],
    );
  }
}
