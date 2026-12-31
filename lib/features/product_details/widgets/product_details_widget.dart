import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/waiting_change.dart';
import 'package:syriacosmeticsmanger/features/product_details/enums/preview_type.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/audio_preview.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/download_preview_file.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/pdf_preview_flutter.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_choices_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_facts_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/waiting_change_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/video_preview.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What buyers see of a product, from its pictures down to the way a search engine shows it.
class ProductDetailsWidget extends StatelessWidget {
  const ProductDetailsWidget({
    super.key,
    required this.product,
    required this.known,
    this.travels,
  });

  /// As the server has it now, which leaves out the names of what it belongs to and its files.
  final Product product;

  /// As the page before this one knew it, with those names and files.
  final Product known;
  final Object? travels;

  static const int _refused = 2;

  String? _category(BuildContext context) {
    if (product.category?.name != null) return product.category!.name;
    if (known.category?.id == _mainCategory) return known.category?.name;
    for (final CategoryModel category
        in context.watch<CategoryController>().categoryList ??
            const <CategoryModel>[]) {
      if (category.id == _mainCategory) return category.name;
    }

    return null;
  }

  int? get _mainCategory =>
      int.tryParse('${product.categoryIds?.firstOrNull?.id}');

  @override
  Widget build(BuildContext context) {
    final String? brand = product.brand?.name ??
        (known.brandId == product.brandId ? known.brand?.name : null);
    final List<DigitalVariation> files =
        product.digitalVariation ?? known.digitalVariation ?? const [];
    final MetaSeoInfo? look = product.metaSeoInfo;

    return ListView(
      padding: const EdgeInsets.only(top: 2, bottom: 24),
      physics: const AlwaysScrollableScrollPhysics(),
      children: <Widget>[
        ProductStageWidget(product: product, brand: brand, travels: travels),
        if (product.requestStatus == _refused &&
            (product.deniedNote?.isNotEmpty ?? false))
          LavkooNoticeWidget(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            icon: Icons.info_outline_rounded,
            color: LavkooPalette.of(context).error,
            title: getTranslated('denied_note', context)!,
            child: LavkooNameText(product.deniedNote!),
          ),
        if (product.waitingChange case final WaitingChange change)
          WaitingChangeWidget(productId: product.id, change: change),
        if (product.productType == 'digital') _files(context, files),
        if ((product.variation?.isNotEmpty ?? false) || files.isNotEmpty)
          ProductChoicesWidget(product: product, files: files),
        ProductPriceReceiptWidget(product: product),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Column(children: <Widget>[
            ProductFactsWidget(
                product: product, brand: brand, category: _category(context)),
            TitleAndDescriptionWidget(
              translations: product.translations ?? const <Translations>[],
              languageList:
                  context.read<SplashController>().configModel?.languageList ??
                      const <Language>[],
              productModel: product,
            ),
            if ((look?.metaTitle?.isNotEmpty ?? false) ||
                (look?.metaDescription?.isNotEmpty ?? false))
              ProductInASearchWidget(look: look!),
          ]),
        ),
        if (product.videoUrl?.isNotEmpty ?? false)
          ProductFilmWidget(address: product.videoUrl!),
      ],
    );
  }

  /// The file buyers get, and the one that lets them have a look before they buy.
  Widget _files(BuildContext context, List<DigitalVariation> files) {
    final String preview = product.previewFileFullUrl?.path ?? '';
    final bool hasOneFile = product.digitalProductType == 'ready_product' &&
        product.digitalFileReady != null &&
        files.isEmpty;
    if (preview.isEmpty && !hasOneFile) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(children: <Widget>[
        if (hasOneFile)
          ProductFileWidget(
              name: product.digitalFileReadyFullUrl?.key ?? '',
              index: 0,
              file: product.digitalFileReadyFullUrl),
        if (preview.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () => showPreview(preview, product.name ?? '',
                product.previewFileFullUrl?.key ?? '', context),
            icon: const Icon(Icons.visibility_outlined, size: 20),
            label: Text(getTranslated('see_preview', context)!),
          ),
      ]),
    );
  }
}

/// Opens a file over the page: a picture in the dark room, everything else in a sheet with what plays it.
void showPreview(
    String url, String productName, String fileName, BuildContext context) {
  final PreviewType type = ProductHelper.getFileType(url);
  if (type == PreviewType.image) {
    showLavkooPhotos(context, <String>[url]);
    return;
  }

  showLavkooSheet<void>(
    context,
    (_) => switch (type) {
      PreviewType.pdf => PdfPreview(url: url, fileName: productName),
      PreviewType.video => VideoPreview(url: url, fileName: productName),
      PreviewType.audio => AudioPreview(url: url, fileName: productName),
      _ => DownloadPreview(url: url, fileName: fileName),
    },
  );
}

/// The name and the words of a product, in one language after the other. Where a language has none, that is said:
/// buyers read the first words there.
class TitleAndDescriptionWidget extends StatefulWidget {
  const TitleAndDescriptionWidget({
    super.key,
    required this.translations,
    required this.languageList,
    required this.productModel,
  });

  final List<Translations> translations;
  final List<Language> languageList;
  final Product? productModel;

  @override
  State<TitleAndDescriptionWidget> createState() =>
      _TitleAndDescriptionWidgetState();
}

class _TitleAndDescriptionWidgetState extends State<TitleAndDescriptionWidget> {
  int? _chosen;

  int get _shown => _chosen ?? _ofTheReader;

  int get _ofTheReader {
    final String reader = LocalizationController.apiLanguageCode(context);
    final int own = widget.languageList.indexWhere(
        (Language language) => language.code?.toLowerCase() == reader);

    return own < 0 ? 0 : own;
  }

  String? _written(String key) {
    if (widget.languageList.isEmpty) return null;
    final String locale =
        widget.languageList[_shown].code?.toLowerCase() ?? '';

    for (final Translations translation in widget.translations) {
      if (translation.locale == locale &&
          translation.key == key &&
          (translation.value?.trim().isNotEmpty ?? false)) {
        return translation.value;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOfTheReader = _shown == _ofTheReader;
    final String? ownName = _written('name');
    final String? ownWords = _written('description');
    final String name = ownName ?? widget.productModel?.name ?? '';
    final String words = ownWords ?? widget.productModel?.details ?? '';
    final TextStyle title =
        LavkooType.small.copyWith(color: palette.mutedText);

    return LavkooGroupWidget(
      title: getTranslated('title_and_description', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.languageList.length > 1) ...<Widget>[
            LavkooChoicesWidget<int>(
              padding: EdgeInsets.zero,
              clipBehavior: Clip.none,
              choices: <int, String>{
                for (final (int index, Language language)
                    in widget.languageList.indexed)
                  index: ServedWords.ofLanguage(language.name ?? '', context),
              },
              chosen: _shown,
              onChosen: (int index) => setState(() => _chosen = index),
            ),
            const SizedBox(height: 14),
          ],
          if (!isOfTheReader && ownName == null && ownWords == null) ...<Widget>[
            Text(getTranslated('no_words_in_this_language', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.warning)),
            const SizedBox(height: 12),
          ],
          Text(getTranslated('title_text', context)!, style: title),
          const SizedBox(height: 3),
          LavkooNameText(
              name.isNotEmpty ? name : getTranslated('no_title', context)!,
              style: LavkooType.title.copyWith(color: palette.text)),
          const SizedBox(height: 14),
          Text(getTranslated('description', context)!, style: title),
          const SizedBox(height: 3),
          _Story(
              html: words.trim().isNotEmpty
                  ? words
                  : '<p>${getTranslated('no_description', context)}</p>'),
        ],
      ),
    );
  }
}

/// A long text shows its first lines and opens to the whole of it.
class _Story extends StatefulWidget {
  const _Story({required this.html});

  final String html;

  @override
  State<_Story> createState() => _StoryState();
}

class _StoryState extends State<_Story> {
  static const int _firstLines = 4;

  bool _isOpen = false;

  @override
  void didUpdateWidget(_Story old) {
    super.didUpdateWidget(old);
    if (old.html != widget.html) _isOpen = false;
  }

  bool _isLong(BuildContext context, String words, TextStyle style, double width) {
    final TextPainter lines = TextPainter(
      text: TextSpan(text: words, style: style),
      maxLines: _firstLines,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final bool isLong = lines.didExceedMaxLines;
    lines.dispose();

    return isLong;
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle style =
        LavkooType.note.copyWith(height: 1.75, color: palette.text);
    final String words = readableTextOf(widget.html);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LavkooGrowWidget(
            child: _isOpen
                ? Html(data: widget.html, style: <String, Style>{
                    'body': Style.fromTextStyle(style)
                        .copyWith(margin: Margins.zero, padding: HtmlPaddings.zero),
                  })
                : LavkooNameText(words, maxLines: _firstLines, style: style),
          ),
          if (_isOpen || _isLong(context, words, style, room.maxWidth))
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => setState(() => _isOpen = !_isOpen),
              child: Text(getTranslated(
                  _isOpen ? 'see_less' : 'see_more', context)!),
            ),
        ],
      ),
    );
  }
}

/// The words of a page without its marks, in lines as they were written.
String readableTextOf(String html) => html
    .replaceAll(RegExp(r'<\s*br\s*/?>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'</p>|</h\d>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
    .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&quot;', '"')
    .replaceAll(RegExp('&apos;|&#0?39;'), "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .replaceAll(RegExp(r'\n{2,}'), '\n')
    .trim();
