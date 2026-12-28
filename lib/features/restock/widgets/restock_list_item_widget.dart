import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/models/restock_product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/restock_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/waiting_people_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Buyers in a line before an empty niche: how many wait for this product, for which of its choices, and since when.
class RestockListItemWidget extends StatelessWidget {
  const RestockListItemWidget({super.key, required this.request});

  final Data request;

  /// By this name the page remembers that its rows have been swiped both ways.
  static const String list = 'restock requests';

  int get _buyers => request.restockProductCustomersCount ?? 0;

  void _putBackInStock(BuildContext context) => showLavkooSheet<void>(
      context, (_) => RestockSheetWidget(request: request));

  Future<void> _remove(BuildContext context) => LavkooAskWidget.show(
        context,
        title: getTranslated('remove_request_asked', context)!,
        note: getTranslated('remove_request_note', context)!,
        action: getTranslated('remove_request', context)!,
        onYes: () => context
            .read<RestockController>()
            .deleteRestockListItem(request.id!),
      );

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool canBePutBack = request.product != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: LavkooSwipeRowWidget(
        list: list,
        corner: LavkooShape.card,
        towardsEnd: canBePutBack
            ? LavkooSwipeAct(
                icon: Icons.add_box_outlined,
                label: getTranslated('restock_now', context)!,
                onDone: () => _putBackInStock(context))
            : null,
        towardsStart: LavkooSwipeAct(
            icon: Icons.close_rounded,
            label: getTranslated('remove_request', context)!,
            isForward: false,
            onDone: () => _remove(context)),
        child: LavkooPaneWidget(
          colour: palette.surface,
          padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // The server keeps a request whose buyers it no longer knows: nobody stands in line there.
              if (_buyers > 0) ...<Widget>[
                _waiting(context),
                Divider(
                    height: 1.5, thickness: 1.5, color: palette.strongBorder),
              ],
              _goods(context),
              Row(children: <Widget>[
                TextButton(
                  onPressed: () => _remove(context),
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: palette.mutedText),
                  child: Text(getTranslated('remove_request', context)!),
                ),
                const Spacer(),
                if (canBePutBack)
                  TextButton.icon(
                    onPressed: () => _putBackInStock(context),
                    icon: const Icon(Icons.add_box_outlined, size: 20),
                    label: Text(getTranslated('restock_now', context)!),
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _waiting(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          LavkooFigureText(_buyers.grouped, size: 40, color: palette.text),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(getTranslated('buyers_who_wait', context)!,
                    style: LavkooType.small.copyWith(color: palette.mutedText)),
                const SizedBox(height: 6),
                WaitingPeopleWidget(count: _buyers),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _goods(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Product? product = request.product;
    final List<String> choices = <String>{
      for (final String choice in request.variantKeys ?? const <String>[])
        if (choice.isNotEmpty) ServedWords.ofKind(choice, context),
      if (request.variant?.isNotEmpty ?? false)
        ServedWords.ofKind(request.variant!, context),
    }.toList();

    return InkWell(
      highlightColor: Colors.transparent,
      onTap: product == null
          ? null
          : () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ProductDetailsScreen(productModel: product))),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 14, end: 8, bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooPhotoWidget.arched(
                url: product?.thumbnailFullUrl?.path ?? '', size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LavkooProductNameWidget(
                      name: product?.name,
                      brand: product?.brand?.name,
                      maxLines: 4),
                  if (choices.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: LavkooNameText(listed(context, choices),
                          style:
                              LavkooType.small.copyWith(color: palette.warning)),
                    ),
                  if (request.updatedAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                          '${getTranslated('last_request', context)} '
                          '${DayNames.ago(context, request.updatedAt)}',
                          style: LavkooType.note
                              .copyWith(color: palette.mutedText)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
