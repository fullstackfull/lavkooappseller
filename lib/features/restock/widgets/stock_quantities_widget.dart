import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// How many of a product there are, for the whole of it or for each of its choices, in one sheet.
class StockQuantitiesWidget extends StatelessWidget {
  const StockQuantitiesWidget({
    super.key,
    required this.title,
    required this.product,
    required this.totalName,
    required this.saveName,
    required this.total,
    required this.isBusy,
    required this.onSave,
    this.variations,
    this.asked = const <String>[],
  });

  final String title;
  final Product product;
  final String totalName;
  final String saveName;
  final TextEditingController total;
  final bool isBusy;
  final VoidCallback onSave;

  /// Where the numbers of the choices are kept. The whole is then their sum and is only read.
  final RestockController? variations;

  /// The choices buyers are waiting for.
  final List<String> asked;

  bool get _hasChoices =>
      variations != null && (product.variation?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: title,
      actions: <Widget>[
        OutlinedButton(
          onPressed: isBusy ? null : () => Navigator.pop(context),
          child: Text(getTranslated('cancel', context)!),
        ),
        LavkooBusyButtonWidget(
            text: saveName, isBusy: isBusy, onPressed: onSave),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomImageWidget(
                    image: product.thumbnailFullUrl?.path ?? '',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(product.name ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: robotoMedium.copyWith(
                              fontSize: 14.5,
                              height: 1.4,
                              color: palette.text)),
                      Text(
                          PriceConverter.convertPrice(
                              context, product.unitPrice,
                              discountType: product.discountType,
                              discount: product.discount),
                          style: robotoBold.copyWith(
                              fontSize: 14.5, color: palette.primary)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            if (_hasChoices) ...<Widget>[
              _whole(palette),
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 4),
                child: Row(children: <Widget>[
                  Expanded(
                      child: Text(getTranslated('variation', context)!,
                          style: robotoBold.copyWith(
                              fontSize: 14, color: palette.text))),
                  SizedBox(
                      width: 104,
                      child: Text(getTranslated('stock', context)!,
                          textAlign: TextAlign.center,
                          style: robotoBold.copyWith(
                              fontSize: 14, color: palette.text))),
                ]),
              ),
              for (int index = 0; index < product.variation!.length; index++)
                _choice(context, palette, index),
            ] else
              _field(
                  controller: total,
                  label: totalName,
                  autofocus: true,
                  onDone: onSave),
          ]),
    );
  }

  Widget _whole(LavkooPalette palette) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: palette.surfaceAlt,
            borderRadius: BorderRadius.circular(LavkooShape.inner)),
        child: Row(children: <Widget>[
          Expanded(
              child: Text(totalName,
                  style: robotoMedium.copyWith(
                      fontSize: 14, color: palette.mutedText))),
          ListenableBuilder(
            listenable: total,
            builder: (_, __) => Text(total.text,
                style: robotoBold.copyWith(fontSize: 20, color: palette.text)),
          ),
        ]),
      );

  Widget _choice(BuildContext context, LavkooPalette palette, int index) {
    final String name = product.variation![index].type ?? '';
    final bool isLast = index == product.variation!.length - 1;
    final List<FocusNode> focus = variations!.variationQuantityFocusnode;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: <Widget>[
        Expanded(
          child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(name,
                    style: robotoMedium.copyWith(
                        fontSize: 14, color: palette.text)),
                if (asked.contains(name))
                  LavkooPillWidget(
                      text: getTranslated('buyers_wait_for_it', context) ?? '',
                      color: palette.warning),
              ]),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 104,
          child: _field(
            controller: variations!.variationQuantityController[index],
            focusNode: focus[index],
            about: name,
            action: isLast ? TextInputAction.done : TextInputAction.next,
            onDone: isLast ? null : focus[index + 1].requestFocus,
            onChanged: (_) => variations!.calculateVariationQuantity(),
          ),
        ),
      ]),
    );
  }

  Widget _field({
    required TextEditingController controller,
    FocusNode? focusNode,
    String? label,
    String? about,
    bool autofocus = false,
    TextInputAction action = TextInputAction.done,
    VoidCallback? onDone,
    ValueChanged<String>? onChanged,
  }) =>
      Semantics(
        label: about,
        child: ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, _) => TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            textAlign: label == null ? TextAlign.center : TextAlign.start,
            keyboardType: TextInputType.number,
            textInputAction: action,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly
            ],
            decoration: InputDecoration(
                labelText: label,
                isDense: label == null,
                errorText: controller.text.isEmpty
                    ? getTranslated('quantity_is_missing', context)
                    : null),
            onChanged: onChanged,
            onSubmitted: onDone == null ? null : (_) => onDone(),
          ),
        ),
      );
}
