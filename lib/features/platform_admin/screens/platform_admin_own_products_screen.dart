import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_fits_text_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_own_products_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_product_details_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_product_figures_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The platform's own products of one market: their words, their pictures, whether customers see them, and a new one
/// begun as a draft. How a product is filed, and its price and stock, are pages of their own, each by its own key.
class PlatformAdminOwnProductsScreen extends StatefulWidget {
  final PlatformAdminOwnProductsController part;
  final PlatformAdminFiguresController figures;

  const PlatformAdminOwnProductsScreen(
      {super.key, required this.part, required this.figures});

  @override
  State<PlatformAdminOwnProductsScreen> createState() =>
      _PlatformAdminOwnProductsScreenState();
}

enum _View { product, figures, details }

class _PlatformAdminOwnProductsScreenState
    extends State<PlatformAdminOwnProductsScreen> {
  final TextEditingController _search = TextEditingController();
  int? _opened;
  _View _view = _View.product;
  bool _isAdding = false;

  PlatformAdminOwnProductsController get _part => widget.part;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(int productId) {
    _part.forgetRefusal();
    _part.open(productId, force: true);
    _go(_View.product);
    setState(() => _opened = productId);
  }

  void _go(_View view) {
    _part.forgetRefusal();
    widget.figures.forgetRefusal();
    setState(() => _view = view);
  }

  void _openFigures(int productId) {
    widget.figures.open(productId, force: true);
    _go(_View.figures);
  }

  /// A product that was given its first price can be shown, so what is on the page is read again.
  void _leaveFigures(int productId) {
    _part.open(productId, force: true);
    _go(_View.product);
  }

  void _backToTheList() {
    _part.forgetRefusal();
    setState(() {
      _opened = null;
      _isAdding = false;
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          if (_opened case final int productId when !_part.needsOneMarket) {
            if (_view == _View.figures) {
              return PlatformProductFiguresPage(
                  part: widget.figures,
                  productId: productId,
                  onBack: () => _leaveFigures(productId));
            }
            if (_part.product.value case final PlatformOwnProduct product
                when _view == _View.details) {
              return PlatformProductDetailsPage(
                  part: _part,
                  product: product,
                  onBack: () => _go(_View.product));
            }

            return _ProductPage(
              key: ValueKey<int>(productId),
              part: _part,
              productId: productId,
              onBack: _backToTheList,
              onOpenFigures: () => _openFigures(productId),
              onOpenDetails: () => _go(_View.details),
            );
          }
          if (_isAdding && !_part.needsOneMarket) {
            return _NewProductPage(part: _part, onBack: _backToTheList);
          }

          return PlatformManagedListView<PlatformOwnProduct>(
            part: _part,
            held: _part.products,
            onLoad: _part.load,
            onLoadMore: _part.loadMore,
            chooseOneMarket: getTranslated(
                'platform_admin_own_products_one_market', context)!,
            nothingHere:
                getTranslated('platform_admin_no_own_products', context)!,
            above: _above(context),
            tileOf: (PlatformOwnProduct product) =>
                _ProductTile(product: product, onOpen: () => _open(product.id)),
          );
        },
      );

  List<Widget> _above(BuildContext context) => <Widget>[
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onSubmitted: _part.find,
          decoration: InputDecoration(
            hintText: getTranslated('platform_admin_find_product', context),
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _part.search.isEmpty
                ? null
                : IconButton(
                    tooltip:
                        getTranslated('platform_admin_clear_search', context),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _search.clear();
                      _part.find('');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        PlatformChipRow<String?>(
          selected: _part.state,
          options: <PlatformChipOption<String?>>[
            PlatformChipOption<String?>(
                value: null, label: getTranslated('all', context)!),
            for (final String state in const <String>[
              PlatformOwnProduct.visible,
              PlatformOwnProduct.hidden
            ])
              PlatformChipOption<String?>(
                  value: state,
                  label: PlatformAdminTexts.shownOrHidden(context, state)),
          ],
          onSelected: (String? state) => _part.show(state: state),
        ),
        const SizedBox(height: 12),
        if (_part.may(PlatformCapability.productDrafts) &&
            _part.products.value != null) ...<Widget>[
          FilledButton.icon(
            onPressed: () {
              _part.forgetRefusal();
              setState(() => _isAdding = true);
            },
            icon: const Icon(Icons.add_rounded),
            label: Text(getTranslated('platform_admin_new_product', context)!),
          ),
          const SizedBox(height: 12),
        ],
      ];
}

class _ProductTile extends StatelessWidget {
  final PlatformOwnProduct product;
  final VoidCallback onOpen;

  const _ProductTile({required this.product, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.card),
        onTap: onOpen,
        child: PlatformAdminPanel(
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PlatformPicture(address: product.picture),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(product.name,
                            style: robotoBold.copyWith(
                                fontSize: 15, color: palette.text)),
                        const SizedBox(height: 6),
                        Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              PlatformAdminTag(
                                label: PlatformAdminTexts.shownOrHidden(
                                    context, product.state),
                                color: product.isVisible
                                    ? palette.success
                                    : palette.mutedText,
                              ),
                              if (product.code != null)
                                Text(product.code!,
                                    style: robotoRegular.copyWith(
                                        fontSize: 13,
                                        color: palette.mutedText)),
                            ]),
                      ]),
                ),
                Icon(Icons.chevron_right_rounded, color: palette.mutedText),
              ]),
        ),
      ),
    );
  }
}

class _ProductPage extends StatefulWidget {
  final PlatformAdminOwnProductsController part;
  final int productId;
  final VoidCallback onBack;
  final VoidCallback onOpenFigures;
  final VoidCallback onOpenDetails;

  const _ProductPage(
      {super.key,
      required this.part,
      required this.productId,
      required this.onBack,
      required this.onOpenFigures,
      required this.onOpenDetails});

  @override
  State<_ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<_ProductPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  PlatformProductWords? _shown;

  PlatformAdminOwnProductsController get _part => widget.part;

  bool get _isChanged =>
      _shown != null &&
      (_name.text != _shown!.name || _description.text != _shown!.description);

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _show(PlatformProductWords words) {
    _shown = words;
    _name.text = words.name;
    _description.text = words.description;
  }

  Future<void> _choose(String locale, List<PlatformProductWords> words) async {
    if (_isChanged &&
        !await askThePlatformOperator(context,
            title: getTranslated('platform_admin_leave_unsaved', context)!,
            question: getTranslated(
                'platform_admin_leave_unsaved_question', context)!)) {
      return;
    }
    if (mounted) {
      setState(() => _show(words
          .firstWhere((PlatformProductWords each) => each.locale == locale)));
    }
  }

  Future<void> _writeWords(PlatformOwnProduct product) async {
    final PlatformProductWords words = PlatformProductWords(
        locale: _shown!.locale,
        name: _name.text,
        description: _description.text);
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated('platform_admin_save_words', context)!,
      question:
          '${getTranslated('platform_admin_save_product_words_question', context)!}\n${product.name}',
      act: () => _part.writeWords(product.id, words),
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (isDone && mounted) setState(() => _shown = words);
  }

  Future<void> _showOrHide(PlatformOwnProduct product) => carryOutPlatformAct(
        context,
        part: _part,
        title: getTranslated(
            product.isVisible
                ? 'platform_admin_hide_product'
                : 'platform_admin_show_product',
            context)!,
        question:
            '${getTranslated(product.isVisible ? 'platform_admin_hide_product_question' : 'platform_admin_show_product_question', context)!}\n${product.name}',
        act: () => _part.showOrHide(product.id, isVisible: !product.isVisible),
        done: getTranslated('platform_admin_saved', context)!,
      );

  Future<void> _addPicture(PlatformOwnProduct product,
      {required bool isMain}) async {
    final PlatformPickedPicture? picture = await _part.service.pickPicture();
    if (picture == null || !mounted) return;

    await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated(
          isMain
              ? 'platform_admin_change_main_picture'
              : 'platform_admin_add_picture',
          context)!,
      question:
          '${getTranslated('platform_admin_product_picture_question', context)!}\n${product.name}',
      act: () => _part.addPicture(product.id, isMain: isMain, picture: picture),
      done: getTranslated('platform_admin_saved', context)!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final PlatformOwnProduct? product =
        _part.product.value?.id == widget.productId
            ? _part.product.value
            : null;
    if (product != null && product.words.isNotEmpty && _shown == null) {
      _show(product.words.first);
    }
    final bool mayWrite = _part.may(PlatformCapability.productWords);

    return PlatformInsidePage(
      title: product?.name ??
          getTranslated('platform_admin_own_products', context)!,
      note: product?.code,
      onBack: widget.onBack,
      hasUnsaved: _isChanged,
      onRefresh:
          _isChanged ? null : () => _part.open(widget.productId, force: true),
      foot: product == null || !mayWrite
          ? null
          : PlatformFormFoot(
              text: getTranslated('platform_admin_save_words', context)!,
              isBusy: _part.isWriting,
              onPressed: _isChanged && _name.text.trim().isNotEmpty
                  ? () => _writeWords(product)
                  : null,
            ),
      children: <Widget>[
        if (_part.refusal case final PlatformAdminFailure refusal) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 10),
        ],
        PlatformHeldView<PlatformOwnProduct>(
          held: _part.product,
          onRetry: () => _part.open(widget.productId, force: true),
          builder: (BuildContext context, PlatformOwnProduct product) =>
              <Widget>[
            _visibility(context, product),
            const SizedBox(height: 12),
            ..._otherPages(context, product),
            _pictures(context, product),
            const SizedBox(height: 12),
            _words(context, product, mayWrite: mayWrite),
          ],
        ),
      ],
    );
  }

  /// The pages about the product that the grant includes. What was typed here is saved, or left, before one is opened.
  List<Widget> _otherPages(BuildContext context, PlatformOwnProduct product) =>
      <Widget>[
        for (final (
              IconData icon,
              String name,
              PlatformCapability key,
              VoidCallback open
            ) in <(IconData, String, PlatformCapability, VoidCallback)>[
          (
            Icons.sell_outlined,
            getTranslated('platform_admin_price_and_stock', context)!,
            PlatformCapability.productFigures,
            widget.onOpenFigures
          ),
          if (product.details != null)
            (
              Icons.folder_open_outlined,
              getTranslated('platform_admin_product_filing', context)!,
              PlatformCapability.productDetails,
              widget.onOpenDetails
            ),
        ])
          if (_part.may(key))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton.icon(
                onPressed: _isChanged || _part.isWriting ? null : open,
                icon: Icon(icon),
                label: Text(name),
              ),
            ),
      ];

  Widget _visibility(BuildContext context, PlatformOwnProduct product) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminPanel(
      child: PlatformAdminPanelHeading(
        title: getTranslated('platform_admin_in_the_shop', context)!,
        beside: PlatformAdminTag(
          label: PlatformAdminTexts.shownOrHidden(context, product.state),
          color: product.isVisible ? palette.success : palette.mutedText,
        ),
        children: <Widget>[
          if (!product.hasPrice)
            Text(getTranslated('platform_admin_product_needs_price', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5, height: 1.5, color: palette.mutedText)),
          if (_part.may(PlatformCapability.productVisibility) &&
              (product.isVisible || product.hasPrice))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(
                style: platformActionStyle(context),
                onPressed: _part.isWriting ? null : () => _showOrHide(product),
                icon: Icon(
                    product.isVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18),
                label: Text(getTranslated(
                    product.isVisible
                        ? 'platform_admin_hide_product'
                        : 'platform_admin_show_product',
                    context)!),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pictures(BuildContext context, PlatformOwnProduct product) {
    final bool mayAdd = _part.may(PlatformCapability.productPictures);

    return PlatformAdminPanel(
      child: PlatformAdminPanelHeading(
        title:
            '${getTranslated('platform_admin_pictures', context)!} (${product.pictures.length})',
        children: <Widget>[
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
            for (final String picture in product.pictures)
              PlatformPicture(address: picture, size: 84),
          ]),
          if (mayAdd && _part.fits != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: MediaFitsTextWidget(_part.fits!),
            ),
          if (mayAdd)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                TextButton(
                  style: platformActionStyle(context),
                  onPressed: _part.isWriting
                      ? null
                      : () => _addPicture(product, isMain: true),
                  child: Text(getTranslated(
                      'platform_admin_change_main_picture', context)!),
                ),
                if (product.pictures.length < product.mostPictures)
                  TextButton(
                    style: platformActionStyle(context),
                    onPressed: _part.isWriting
                        ? null
                        : () => _addPicture(product, isMain: false),
                    child: Text(
                        getTranslated('platform_admin_add_picture', context)!),
                  ),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _words(BuildContext context, PlatformOwnProduct product,
      {required bool mayWrite}) {
    final PlatformProductWords? shown = _shown;
    final List<String> refused = _part.refusal?.fields ?? const <String>[];
    final TextDirection? direction =
        shown == null ? null : PlatformLanguages.directionOf(shown.locale);

    return PlatformAdminPanel(
      child: PlatformAdminPanelHeading(
        title: getTranslated('platform_admin_words', context)!,
        children: <Widget>[
          const SizedBox(height: 4),
          if (product.words.length > 1) ...<Widget>[
            PlatformChipRow<String>(
              selected: shown?.locale,
              options: <PlatformChipOption<String>>[
                for (final PlatformProductWords words in product.words)
                  PlatformChipOption<String>(
                      value: words.locale,
                      label: PlatformLanguages.name(context, words.locale)),
              ],
              onSelected: (String locale) => _choose(locale, product.words),
            ),
            const SizedBox(height: 14),
          ],
          PlatformTextField(
            name: getTranslated('name', context)!,
            controller: _name,
            isRequired: true,
            isEnabled: mayWrite,
            direction: direction,
            error: PlatformAdminTexts.fieldError(context, refused, 'name'),
            onChanged: (_) => setState(() {}),
          ),
          PlatformTextField(
            name: getTranslated('description', context)!,
            controller: _description,
            lines: 4,
            isEnabled: mayWrite,
            direction: direction,
            error:
                PlatformAdminTexts.fieldError(context, refused, 'description'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }
}

class _NewProductPage extends StatefulWidget {
  final PlatformAdminOwnProductsController part;
  final VoidCallback onBack;

  const _NewProductPage({required this.part, required this.onBack});

  @override
  State<_NewProductPage> createState() => _NewProductPageState();
}

class _NewProductPageState extends State<_NewProductPage> {
  static const String _neededLocale = 'en';

  final Map<String,
          ({TextEditingController name, TextEditingController description})>
      _words = <String,
          ({TextEditingController name, TextEditingController description})>{};
  final TextEditingController _code = TextEditingController();
  int? _categoryId;
  PlatformPickedPicture? _picture;

  PlatformAdminOwnProductsController get _part => widget.part;

  @override
  void initState() {
    super.initState();
    for (final String locale in _part.locales) {
      _words[locale] =
          (name: TextEditingController(), description: TextEditingController());
    }
  }

  @override
  void dispose() {
    for (final ({
      TextEditingController name,
      TextEditingController description
    }) words in _words.values) {
      words.name.dispose();
      words.description.dispose();
    }
    _code.dispose();
    super.dispose();
  }

  bool get _isStarted =>
      _picture != null ||
      _categoryId != null ||
      _code.text.isNotEmpty ||
      _words.values.any((({
                TextEditingController name,
                TextEditingController description
              }) words) =>
          words.name.text.isNotEmpty || words.description.text.isNotEmpty);

  bool get _isComplete =>
      _picture != null &&
      _categoryId != null &&
      _code.text.trim().isNotEmpty &&
      (_words[_neededLocale]?.name.text.trim().isNotEmpty ?? false);

  Future<void> _save() async {
    final PlatformNewProduct product = PlatformNewProduct(
      words: <PlatformProductWords>[
        for (final MapEntry<
            String,
            ({
              TextEditingController name,
              TextEditingController description
            })> words in _words.entries)
          PlatformProductWords(
              locale: words.key,
              name: words.value.name.text,
              description: words.value.description.text),
      ],
      code: _code.text,
      categoryId: _categoryId,
      picture: _picture,
    );
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated('platform_admin_new_product', context)!,
      question:
          '${getTranslated('platform_admin_new_product_question', context)!}\n${PlatformAdminTexts.marketName(context, _part.session.market)}',
      act: () => _part.draft(product),
      done: getTranslated('platform_admin_draft_saved', context)!,
    );
    if (isDone) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final PlatformAdminFailure? refusal = _part.refusal;
    final List<String> refused = refusal?.fields ?? const <String>[];

    return PlatformInsidePage(
      title: getTranslated('platform_admin_new_product', context)!,
      note: PlatformAdminTexts.marketName(context, _part.session.market),
      onBack: widget.onBack,
      hasUnsaved: _isStarted,
      foot: PlatformFormFoot(
        text: getTranslated('platform_admin_save_draft', context)!,
        isBusy: _part.isWriting,
        onPressed: _isComplete ? _save : null,
      ),
      children: <Widget>[
        PlatformAdminNote(
            text: getTranslated('platform_admin_new_product_note', context)!),
        const SizedBox(height: 14),
        if (refusal != null) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 14)
        ],
        PlatformPictureField(
          name: getTranslated('image', context)!,
          isRequired: true,
          picked: _picture,
          fits: _part.fits,
          error: PlatformAdminTexts.fieldError(context, refused, 'picture'),
          onPick: () async {
            final PlatformPickedPicture? picture =
                await _part.service.pickPicture();
            if (picture != null && mounted) setState(() => _picture = picture);
          },
          onRemove: () => setState(() => _picture = null),
        ),
        for (final MapEntry<
            String,
            ({
              TextEditingController name,
              TextEditingController description
            })> words in _words.entries) ...<Widget>[
          PlatformTextField(
            name:
                '${getTranslated('name', context)!} · ${PlatformLanguages.name(context, words.key)}',
            controller: words.value.name,
            isRequired: words.key == _neededLocale,
            direction: PlatformLanguages.directionOf(words.key),
            error: PlatformAdminTexts.fieldError(
                context, refused, 'words.${words.key}.name'),
            onChanged: (_) => setState(() {}),
          ),
          PlatformTextField(
            name:
                '${getTranslated('description', context)!} · ${PlatformLanguages.name(context, words.key)}',
            controller: words.value.description,
            lines: 3,
            direction: PlatformLanguages.directionOf(words.key),
            error: PlatformAdminTexts.fieldError(
                context, refused, 'words.${words.key}.description'),
            onChanged: (_) => setState(() {}),
          ),
        ],
        PlatformTextField(
          name: getTranslated('platform_admin_product_code', context)!,
          note: getTranslated('platform_admin_product_code_note', context),
          controller: _code,
          isRequired: true,
          most: 20,
          direction: TextDirection.ltr,
          formatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]'))
          ],
          error: PlatformAdminTexts.fieldError(context, refused, 'code'),
          onChanged: (_) => setState(() {}),
        ),
        LavkooSelectWidget<int>(
          label: getTranslated('category', context)!,
          placeholder: getTranslated('select_category', context),
          isRequired: true,
          options: <int, String>{
            for (final PlatformProductCategory category in _part.categories)
              category.id: category.name,
          },
          chosen: _categoryId,
          onChosen: (int chosen) => setState(() => _categoryId = chosen),
        ),
      ],
    );
  }
}
