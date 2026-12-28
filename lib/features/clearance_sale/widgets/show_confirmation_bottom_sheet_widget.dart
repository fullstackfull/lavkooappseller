import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_tags_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Asks before the sale is opened to buyers: its tags hang lit, as they are about to on every product of it.
class ShowConfirmationBottomSheetWidget extends StatefulWidget {
  final bool isActive;
  const ShowConfirmationBottomSheetWidget({super.key, required this.isActive});

  @override
  State<ShowConfirmationBottomSheetWidget> createState() =>
      _ShowConfirmationBottomSheetWidgetState();
}

class _ShowConfirmationBottomSheetWidgetState
    extends State<ShowConfirmationBottomSheetWidget> {
  bool _isSent = false;

  Future<void> _turn() async {
    setState(() => _isSent = true);
    await Provider.of<ClearanceSaleController>(context, listen: false)
        .updateConfigStatus(widget.isActive ? 1 : 0);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('clearance_sale_confirmation', context)!,
        actions: <Widget>[
          OutlinedButton(
              onPressed: _isSent ? null : () => Navigator.pop(context),
              child: Text(getTranslated('cancel', context)!)),
          LavkooBusyButtonWidget(
              text: getTranslated('turn_on', context)!,
              isBusy: _isSent,
              onPressed: _turn),
        ],
        child: LavkooSaleTagsWidget(
          tags: 3,
          isOn: true,
          words: getTranslated('clearance_sale_customer_message', context)!,
        ),
      );
}
