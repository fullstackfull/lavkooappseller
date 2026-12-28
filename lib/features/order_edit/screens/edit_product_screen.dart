import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/cart_item_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/edit_product_search_suggestion.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/order_edit_sums_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/save_order_edit_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The slip of an order, to be corrected: its goods line by line, what was changed readable beside what it was, and at
/// the foot what the order came to and what it comes to now.
class EditProductScreen extends StatefulWidget {
  const EditProductScreen({super.key, required this.orderDetails});

  final List<OrderDetailsModel> orderDetails;

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late final OrderEditController _edit = context.read<OrderEditController>();
  late final int _orderId = widget.orderDetails.first.orderId ?? 0;

  Order? get _order => widget.orderDetails.first.order;

  @override
  void initState() {
    super.initState();
    _edit.setProductToCart(widget.orderDetails);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _edit.editOrderValidation(_orderId));
  }

  @override
  void dispose() {
    _edit.leave();
    super.dispose();
  }

  Future<void> _save() async {
    final bool? isSaved = await showLavkooSheet<bool>(
      context,
      (_) => SaveOrderEditSheetWidget(
        before: _order?.orderAmount,
        currencyCode: _order?.currencyCode,
        send: (ValueChanged<String> tell) => _edit.editOrderSubmit(
          <String, dynamic>{
            'order_id': '$_orderId',
            'products': jsonEncode(_edit.cartList)
          },
          tell: tell,
        ),
      ),
    );
    if ((isSaved ?? false) && mounted) Navigator.of(context).pop();
  }

  void _leave() => Navigator.of(context).maybePop();

  void _add() => showLavkooSheet<void>(
      context, (_) => EditProductSearchSuggestion(orderId: _orderId));

  @override
  Widget build(BuildContext context) {
    final OrderEditController edit = context.watch<OrderEditController>();
    final bool maySave = !edit.isLoading &&
        edit.refusal == null &&
        edit.sum != null &&
        OrderEditSumsWidget.isAnother(context, edit, _order?.orderAmount);

    return AskBeforeLeavingWidget(
      isChanged: edit.isChanged,
      child: Scaffold(
      appBar: CustomAppBarWidget(
          title: '${getTranslated('edit_order', context)} #$_orderId',
          onBackPressed: _leave),
      body: AmountsInWidget(
        currencyCode: _order?.currencyCode,
        child: Column(children: <Widget>[
          Expanded(child: _slip(edit)),
          LavkooBottomBarWidget(
            above: OrderEditSumsWidget(
                edit: edit,
                before: _order?.orderAmount,
                isPaidToTheCourier:
                    _order?.paymentMethod == 'cash_on_delivery'),
            children: <Widget>[
              OutlinedButton(
                onPressed: _leave,
                child: Text(getTranslated('cancel', context)!),
              ),
              FilledButton(
                onPressed: maySave ? _save : null,
                child: Text(getTranslated('save_changes', context)!),
              ),
            ],
          ),
        ]),
      ),
    ));
  }

  Widget _slip(OrderEditController edit) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOnlyOne = edit.cartList.length == 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        Semantics(
          container: true,
          label: getTranslated('products_list', context),
          child: DecoratedBox(
            decoration: LavkooShape.paper(context, corner: LavkooShape.card),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final line in edit.lines) ...<Widget>[
                  ItemCartWidget(
                      key: ObjectKey(line),
                      line: line,
                      isOnlyOne: isOnlyOne && !line.isTakenOut),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: LavkooDottedLineWidget(height: 1),
                  ),
                ],
                _AddALine(onTap: _add),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 18, 8, 0),
          child: Text(
              getTranslated(
                  'after_editing_the_price_will_be_updated_to_the_latest',
                  context)!,
              style: LavkooType.note
                  .copyWith(height: 1.55, color: palette.mutedText)),
        ),
      ],
    );
  }
}

/// The free line at the end of the slip.
class _AddALine extends StatelessWidget {
  const _AddALine({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 18),
        child: Row(children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: palette.fill,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32), bottom: Radius.circular(14)),
            ),
            child: Icon(Icons.add_rounded, size: 28, color: palette.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(getTranslated('add_product', context)!,
                style: LavkooType.title.copyWith(color: palette.text)),
          ),
        ]),
      ),
    );
  }
}
