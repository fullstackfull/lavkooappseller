import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_name.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_stock_glass.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_tag_widget.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The price and the stock of one product of the platform. Each is a form of its own, by its own key, and is agreed to
/// with what it is now beside what it becomes (F-048).
class PlatformProductFiguresPage extends StatelessWidget {
  final PlatformAdminFiguresController part;
  final int productId;
  final VoidCallback onBack;

  const PlatformProductFiguresPage(
      {super.key,
      required this.part,
      required this.productId,
      required this.onBack});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[part, part.session]),
        builder: (BuildContext context, _) {
          final PlatformProductFigures? figures =
              part.figures.value?.id == productId ? part.figures.value : null;

          return PlatformInsidePage(
            title: getTranslated('platform_admin_price_and_stock', context)!,
            note: figures?.name,
            onBack: onBack,
            onRefresh: () => part.readAgain(productId),
            children: <Widget>[
              PlatformRefusalView(
                  part: part, onReadAgain: () => part.readAgain(productId)),
              PlatformHeldView<PlatformProductFigures>(
                held: part.figures,
                onRetry: () => part.open(productId, force: true),
                builder:
                    (BuildContext context, PlatformProductFigures figures) =>
                        <Widget>[
                  PlatformMarketNameWidget(figures.market),
                  const SizedBox(height: 8),
                  Text(getTranslated('platform_admin_figures_note', context)!,
                      style: LavkooType.note.copyWith(
                          height: 1.55,
                          color: LavkooPalette.of(context).secondText)),
                  const SizedBox(height: 14),
                  _PriceForm(
                      key:
                          ValueKey<String>(figures.asPrice.toJson().toString()),
                      part: part,
                      figures: figures),
                  const SizedBox(height: 36),
                  _StockForm(
                      key: ValueKey<String>(
                          '${figures.stock}/${figures.held}/${figures.variants.map((PlatformVariantFigures variant) => variant.stock)}'),
                      part: part,
                      figures: figures),
                ],
              ),
            ],
          );
        },
      );
}

/// Why something cannot be set from here, in place of the button that would set it.
class _SetElsewhere extends StatelessWidget {
  final String reason;

  const _SetElsewhere({required this.reason});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(PlatformAdminTexts.notPossible(context, reason),
            style: LavkooType.note.copyWith(
                height: 1.5, color: LavkooPalette.of(context).secondText)),
      );
}

class _PriceForm extends StatefulWidget {
  final PlatformAdminFiguresController part;
  final PlatformProductFigures figures;

  const _PriceForm({super.key, required this.part, required this.figures});

  @override
  State<_PriceForm> createState() => _PriceFormState();
}

class _PriceFormState extends State<_PriceForm> {
  late final TextEditingController _price =
      TextEditingController(text: widget.figures.price);
  late final TextEditingController _discount =
      TextEditingController(text: widget.figures.discount);
  late final Map<String, TextEditingController> _variants =
      <String, TextEditingController>{
    for (final PlatformVariantFigures variant in widget.figures.variants)
      variant.key: TextEditingController(text: variant.price),
  };
  late String _discountType = widget.figures.discountType;

  List<TextEditingController> get _amounts =>
      <TextEditingController>[_price, _discount, ..._variants.values];

  @override
  void dispose() {
    for (final TextEditingController amount in _amounts) {
      amount.dispose();
    }
    super.dispose();
  }

  bool get _isComplete => _amounts.every((TextEditingController amount) =>
      double.tryParse(amount.text.trim()) != null);

  /// An amount as the server writes one in this market, so that what was only typed shorter is no change.
  String _written(TextEditingController amount) {
    final List<String> parts = amount.text.trim().split('.');
    final String after = parts.length > 1 ? parts[1] : '';
    final String whole = parts.first.isEmpty
        ? '0'
        : parts.first.replaceFirst(RegExp(r'^0+(?=\d)'), '');

    return widget.figures.decimals == 0 && after.isEmpty
        ? whole
        : '$whole.${after.padRight(widget.figures.decimals, '0')}';
  }

  PlatformProductPrice get _asked => PlatformProductPrice(
        price: _written(_price),
        discount: _written(_discount),
        discountType: _discountType,
        variants: <String, String>{
          for (final MapEntry<String, TextEditingController> variant
              in _variants.entries)
            variant.key: _written(variant.value),
        },
      );

  String _inMoney(String amount) =>
      PlatformAdminTexts.money(amount, widget.figures.currency, language: AmountInWords.languageOf(context));

  String _discountText(String amount, String type) =>
      type == PlatformProductFigures.percent ? AmountInWords.percent(amount, language: AmountInWords.languageOf(context)) : _inMoney(amount);

  List<PlatformChange> _changes(PlatformProductPrice asked) =>
      PlatformChange.among(<PlatformChange>[
        PlatformChange(
            name: getTranslated('price', context)!,
            before: _inMoney(widget.figures.price),
            after: _inMoney(asked.price)),
        for (final PlatformVariantFigures variant in widget.figures.variants)
          PlatformChange(
              name: listed(context,
                  <String?>[getTranslated('price', context), variant.key]),
              before: _inMoney(variant.price),
              after: _inMoney(asked.variants[variant.key]!)),
        PlatformChange(
            name: getTranslated('discount', context)!,
            before: _discountText(
                widget.figures.discount, widget.figures.discountType),
            after: _discountText(asked.discount, asked.discountType)),
      ]);

  Future<void> _save() {
    final PlatformProductPrice asked = _asked;

    return carryOutPlatformAct(
      context,
      part: widget.part,
      title: getTranslated('platform_admin_change_price', context)!,
      question:
          '${getTranslated('platform_admin_change_price_question', context)!}\n${widget.figures.name}',
      changes: _changes(asked),
      act: () => widget.part.setPrice(widget.figures, asked),
      done: getTranslated('platform_admin_saved', context)!,
    );
  }

  Widget _amount(TextEditingController amount, String name, String field,
          {required bool isEnabled}) =>
      PlatformTextField(
        name: name,
        controller: amount,
        isRequired: true,
        isEnabled: isEnabled,
        keyboard: const TextInputType.numberWithOptions(decimal: true),
        direction: TextDirection.ltr,
        formatters: <TextInputFormatter>[
          FilteringTextInputFormatter.allow(RegExp('[0-9.]'))
        ],
        error: PlatformAdminTexts.fieldError(
            context, widget.part.refusal?.fields ?? const <String>[], field),
        onChanged: (_) => setState(() {}),
      );

  @override
  Widget build(BuildContext context) {
    final String? elsewhere = widget.figures.priceIsNotSetHere;
    final bool isEnabled =
        elsewhere == null && widget.part.may(PlatformCapability.productPrices);
    final bool isChanged = _isComplete && _changes(_asked).isNotEmpty;

    final bool isLess = (double.tryParse(_discount.text.trim()) ?? 0) > 0;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PlatformTagWidget(
            isLit: isChanged,
            child: Column(children: <Widget>[
              LavkooFigureText(
                  _inMoney(_price.text.trim().isEmpty ? '—' : _written(_price)),
                  size: 38,
                  weight: 300,
                  align: TextAlign.center),
              LavkooGrowWidget(
                child: isLess
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                            '${getTranslated('discount', context)!}: ${lavkooApart(_discountText(_discount.text.trim(), _discountType))}',
                            textAlign: TextAlign.center,
                            style: LavkooType.words(14, FontWeight.w700,
                                LavkooPalette.of(context).accent)),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          if (elsewhere != null) ...<Widget>[
            _SetElsewhere(reason: elsewhere),
            const SizedBox(height: 14),
          ],
          _amount(
              _price,
              '${getTranslated('price', context)!} (${widget.figures.currency})',
              'price',
              isEnabled: isEnabled),
          for (final (
                int place,
                MapEntry<String, TextEditingController> variant
              ) in _variants.entries.indexed)
            _amount(variant.value, variant.key, 'variants.$place.price',
                isEnabled: isEnabled),
          if (isEnabled) ...<Widget>[
            Text(getTranslated('discount', context)!, style: LavkooType.label),
            const SizedBox(height: 8),
            PlatformChipRow<String>(
              selected: _discountType,
              options: <PlatformChipOption<String>>[
                PlatformChipOption<String>(
                    value: PlatformProductFigures.percent,
                    label: getTranslated('percentage', context)!),
                PlatformChipOption<String>(
                    value: PlatformProductFigures.flat,
                    label: getTranslated('amount', context)!),
              ],
              onSelected: (String type) => setState(() => _discountType = type),
            ),
            const SizedBox(height: 14),
          ],
          _amount(
              _discount,
              '${getTranslated('discount', context)!} (${_discountType == PlatformProductFigures.percent ? '%' : widget.figures.currency})',
              'discount',
              isEnabled: isEnabled),
          if (isEnabled)
            LavkooBusyButtonWidget(
              text: getTranslated('platform_admin_change_price', context)!,
              icon: Icons.sell_outlined,
              isBusy: false,
              onPressed: isChanged && !widget.part.isWriting ? _save : null,
            ),
        ]);
  }
}

class _StockForm extends StatefulWidget {
  final PlatformAdminFiguresController part;
  final PlatformProductFigures figures;

  const _StockForm({super.key, required this.part, required this.figures});

  @override
  State<_StockForm> createState() => _StockFormState();
}

class _StockFormState extends State<_StockForm> {
  final TextEditingController _stock = TextEditingController();
  final TextEditingController _note = TextEditingController();
  late String? _variant = widget.figures.variants.firstOrNull?.key;
  String? _reason;

  @override
  void dispose() {
    _stock.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _now => widget.figures.stockOf(_variant);
  int get _held => widget.figures.heldOf(_variant);

  Future<void> _save() {
    final PlatformStockChange change = PlatformStockChange(
        stock: int.parse(_stock.text),
        seen: _now,
        reason: _reason!,
        note: _note.text,
        variant: _variant);

    return carryOutPlatformAct(
      context,
      part: widget.part,
      title: getTranslated('platform_admin_change_stock', context)!,
      question: <String>[
        getTranslated('platform_admin_change_stock_question', context)!,
        widget.figures.name,
        PlatformAdminTexts.stockChangeReason(context, change.reason),
      ].join('\n'),
      changes: <PlatformChange>[
        PlatformChange(
            name: listed(context, <String?>[
              getTranslated('platform_admin_stock_available', context),
              _variant
            ]),
            before: '$_now',
            after: '${change.stock}'),
      ],
      act: () => widget.part.setStock(widget.figures.id, change),
      done: getTranslated('platform_admin_saved', context)!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? elsewhere = widget.figures.stockIsNotSetHere;
    final bool mayChange =
        elsewhere == null && widget.part.may(PlatformCapability.productStock);
    final int? wanted = int.tryParse(_stock.text);
    final bool isBelowHeld = wanted != null && wanted < _held;

    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated('platform_admin_stock_available', context)!,
              style: LavkooType.words(18, FontWeight.w800, palette.text)),
          const SizedBox(height: 14),
          if (widget.figures.variants.isNotEmpty) ...<Widget>[
            PlatformChipRow<String>(
              selected: _variant,
              options: <PlatformChipOption<String>>[
                for (final PlatformVariantFigures variant
                    in widget.figures.variants)
                  PlatformChipOption<String>(
                      value: variant.key, label: variant.key),
              ],
              onSelected: (String variant) =>
                  setState(() => _variant = variant),
            ),
            const SizedBox(height: 16),
          ],
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: <Widget>[
            PlatformStockGlass(now: _now, held: _held, wanted: wanted),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _Count(
                        name:
                            getTranslated('platform_admin_stock_now', context)!,
                        count: _now,
                        isFirst: true),
                    const SizedBox(height: 14),
                    _Count(
                        name: getTranslated(
                            'platform_admin_stock_held', context)!,
                        count: _held),
                  ]),
            ),
          ]),
          if (elsewhere != null) ...<Widget>[
            const SizedBox(height: 14),
            _SetElsewhere(reason: elsewhere),
          ],
          if (mayChange) ...<Widget>[
            const SizedBox(height: 22),
            PlatformTextField(
              name: getTranslated('platform_admin_stock_new', context)!,
              controller: _stock,
              isRequired: true,
              keyboard: TextInputType.number,
              direction: TextDirection.ltr,
              most: 9,
              formatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
              error: isBelowHeld
                  ? getTranslated(
                      'platform_admin_not_possible_stock_held', context)
                  : PlatformAdminTexts.fieldError(context,
                      widget.part.refusal?.fields ?? const <String>[], 'stock'),
              onChanged: (_) => setState(() {}),
            ),
            LavkooSelectWidget<String>(
              label: getTranslated('reason', context)!,
              isRequired: true,
              options: <String, String>{
                for (final String reason in widget.figures.reasons)
                  reason: PlatformAdminTexts.stockChangeReason(context, reason),
              },
              chosen: _reason,
              onChosen: (String reason) => setState(() => _reason = reason),
            ),
            const SizedBox(height: 16),
            PlatformTextField(
              name: getTranslated('note', context)!,
              controller: _note,
              lines: 2,
              most: 500,
              onChanged: (_) => setState(() {}),
            ),
            LavkooBusyButtonWidget(
              text: getTranslated('platform_admin_change_stock', context)!,
              icon: Icons.inventory_2_outlined,
              isBusy: false,
              onPressed: wanted != null &&
                      wanted != _now &&
                      !isBelowHeld &&
                      _reason != null &&
                      !widget.part.isWriting
                  ? _save
                  : null,
            ),
          ],
        ]);
  }
}

class _Count extends StatelessWidget {
  final String name;
  final int count;
  final bool isFirst;

  const _Count({required this.name, required this.count, this.isFirst = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('$count',
              style: LavkooType.figure(isFirst ? 40 : 24,
                  weight: 300, color: palette.text)),
          Text(name,
              style: LavkooType.note.copyWith(color: palette.secondText)),
        ]);
  }
}
