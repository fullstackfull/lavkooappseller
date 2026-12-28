import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_asked_bottle.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks the seller of one product to count it: the number of the product, and what the seller should know. It changes no
/// stock, and says so.
class PlatformStockReviewSheet extends StatefulWidget {
  const PlatformStockReviewSheet._({required this.controller});

  final PlatformAdminController controller;

  static Future<void> show(BuildContext context) {
    final PlatformAdminController controller =
        context.read<PlatformAdminController>();

    return showLavkooSheet<void>(
        context, (_) => PlatformStockReviewSheet._(controller: controller));
  }

  @override
  State<PlatformStockReviewSheet> createState() =>
      _PlatformStockReviewSheetState();
}

class _PlatformStockReviewSheetState extends State<PlatformStockReviewSheet> {
  final TextEditingController _product = TextEditingController();
  final TextEditingController _note = TextEditingController();
  PlatformAdminFailure? _refusal;

  static const int _longestNote = 2000;

  @override
  void dispose() {
    _product.dispose();
    _note.dispose();
    super.dispose();
  }

  /// A product is named by its number: the server refuses anything that is not the id of a row.
  int? get _productId {
    final int? given = int.tryParse(_product.text.trim());

    return given != null && given > 0 ? given : null;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, _) => LavkooSheetWidget(
          title:
              getTranslated('platform_admin_ask_for_a_stock_review', context)!,
          above: _refusal == null
              ? null
              : PlatformAdminFailureBanner(failure: _refusal!),
          actions: <Widget>[
            LavkooBusyButtonWidget(
              icon: Icons.send_outlined,
              text: getTranslated('platform_admin_ask', context)!,
              isBusy: widget.controller.askingAboutProductId != null,
              onPressed: _productId == null ? null : _ask,
            ),
          ],
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(children: <Widget>[
                  const PlatformAskedBottle(isWaiting: true, height: 74),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                        getTranslated(
                            'platform_admin_stock_review_writes_no_stock',
                            context)!,
                        style: LavkooType.note.copyWith(
                            height: 1.6,
                            color: LavkooPalette.of(context).secondText)),
                  ),
                ]),
                const SizedBox(height: 18),
                PlatformTextField(
                  name:
                      getTranslated('platform_admin_product_number', context)!,
                  controller: _product,
                  isRequired: true,
                  keyboard: TextInputType.number,
                  direction: TextDirection.ltr,
                  formatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                PlatformTextField(
                  name: getTranslated(
                      'platform_admin_stock_review_note', context)!,
                  controller: _note,
                  lines: 3,
                  most: _longestNote,
                ),
              ]),
        ),
      );

  Future<void> _ask() async {
    final int? productId = _productId;
    if (productId == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _refusal = null);
    final String note = _note.text.trim();
    final PlatformAdminFailure? refusal = await withAFreshProof(
      context,
      widget.controller,
      () => widget.controller.askForAStockReview(
          productId: productId, note: note.isEmpty ? null : note),
      title: getTranslated('platform_admin_ask_for_a_stock_review', context),
    );
    if (!mounted) return;
    if (refusal != null) return setState(() => _refusal = refusal);

    LavkooHaptics.success();
    Navigator.of(context).pop();
  }
}
