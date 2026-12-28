import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_own_products_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_back_label.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// How one product of the platform is filed: its code, its category, its unit and the least a customer may order.
class PlatformProductDetailsPage extends StatefulWidget {
  final PlatformAdminOwnProductsController part;
  final PlatformOwnProduct product;
  final VoidCallback onBack;

  const PlatformProductDetailsPage(
      {super.key,
      required this.part,
      required this.product,
      required this.onBack});

  @override
  State<PlatformProductDetailsPage> createState() =>
      _PlatformProductDetailsPageState();
}

class _PlatformProductDetailsPageState
    extends State<PlatformProductDetailsPage> {
  late final PlatformProductDetails _seen = widget.product.details!;
  late final TextEditingController _code =
      TextEditingController(text: _seen.code);
  late final TextEditingController _leastQuantity =
      TextEditingController(text: '${_seen.leastQuantity}');
  late int? _categoryId = _seen.categoryId;
  late String? _unit = _seen.unit;

  PlatformAdminOwnProductsController get _part => widget.part;

  @override
  void dispose() {
    _code.dispose();
    _leastQuantity.dispose();
    super.dispose();
  }

  PlatformProductDetails get _asked => PlatformProductDetails(
        code: _code.text.trim(),
        categoryId: _categoryId,
        unit: _unit,
        leastQuantity: int.tryParse(_leastQuantity.text) ?? _seen.leastQuantity,
      );

  Map<int, String> get _categories => <int, String>{
        for (final PlatformProductCategory category in _part.categories)
          category.id: category.name,
      };

  bool get _isComplete =>
      _code.text.trim().isNotEmpty &&
      (int.tryParse(_leastQuantity.text) ?? 0) > 0;

  List<PlatformChange> _changes(PlatformProductDetails asked) =>
      PlatformChange.among(<PlatformChange>[
        PlatformChange(
            name: getTranslated('platform_admin_product_code', context)!,
            before: _seen.code ?? '',
            after: asked.code!),
        PlatformChange(
            name: getTranslated('category', context)!,
            before: _categories[_seen.categoryId] ?? '',
            after: _categories[asked.categoryId] ?? '',
            isFigure: false),
        PlatformChange(
            name: getTranslated('unit', context)!,
            before: _seen.unit ?? '',
            after: asked.unit ?? '',
            isFigure: false),
        PlatformChange(
            name: getTranslated('minimum_order_quantity', context)!,
            before: '${_seen.leastQuantity}',
            after: '${asked.leastQuantity}'),
      ]);

  Future<void> _save() async {
    final PlatformProductDetails asked = _asked;
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated('platform_admin_product_filing', context)!,
      question:
          '${getTranslated('platform_admin_product_filing_question', context)!}\n${widget.product.name}',
      changes: _changes(asked),
      act: () => _part.writeDetails(widget.product, asked),
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (isDone) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> refused = _part.refusal?.fields ?? const <String>[];
    final bool isChanged = _asked.changedFrom(_seen).isNotEmpty;

    return PlatformInsidePage(
      title: getTranslated('platform_admin_product_filing', context)!,
      note: widget.product.name,
      onBack: widget.onBack,
      hasUnsaved: isChanged,
      foot: PlatformFormFoot(
        text: getTranslated('save', context)!,
        isBusy: _part.isWriting,
        onPressed: isChanged && _isComplete ? _save : null,
      ),
      children: <Widget>[
        PlatformRefusalView(
            part: _part,
            onReadAgain: () => _part.open(widget.product.id, force: true)),
        PlatformBackLabel(
          name: widget.product.name,
          code: _code.text,
          facts: <(String, String)>[
            (
              getTranslated('category', context)!,
              _categories[_categoryId] ?? ''
            ),
            (getTranslated('unit', context)!, _unit ?? ''),
            (
              getTranslated('minimum_order_quantity', context)!,
              _leastQuantity.text
            ),
          ],
        ),
        const SizedBox(height: 24),
        PlatformTextField(
          name: getTranslated('platform_admin_product_code', context)!,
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
          options: _categories,
          chosen: _categoryId,
          onChosen: (int chosen) => setState(() => _categoryId = chosen),
        ),
        const SizedBox(height: 16),
        if (widget.product.units.isNotEmpty) ...<Widget>[
          LavkooSelectWidget<String>(
            label: getTranslated('unit', context)!,
            isRequired: true,
            options: <String, String>{
              for (final String unit in widget.product.units) unit: unit,
            },
            chosen: _unit,
            onChosen: (String chosen) => setState(() => _unit = chosen),
          ),
          const SizedBox(height: 16),
        ],
        PlatformTextField(
          name: getTranslated('minimum_order_quantity', context)!,
          controller: _leastQuantity,
          isRequired: true,
          keyboard: TextInputType.number,
          direction: TextDirection.ltr,
          most: 6,
          formatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly
          ],
          error: PlatformAdminTexts.fieldError(
              context, refused, 'minimum_order_qty'),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}
