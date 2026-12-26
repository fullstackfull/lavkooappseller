import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'dart:async';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/barcode/controllers/barcode_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';

class BarCodeGenerateScreen extends StatefulWidget {
  final Product? product;
  const BarCodeGenerateScreen({super.key, this.product});

  @override
  State<BarCodeGenerateScreen> createState() => _BarCodeGenerateScreenState();
}

class _BarCodeGenerateScreenState extends State<BarCodeGenerateScreen> {
  TextEditingController quantityController = TextEditingController();
  int barCodeQuantity = 4;

  @override
  void initState() {
    super.initState();
    quantityController.text = '4';
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  void _generate(BarcodeController barCodeController, int quantity) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (quantity > 270 || quantity == 0) {
      showCustomSnackBarWidget(getTranslated('please_enter_from_1_to_270', context), context);
    } else {
      barCodeController.setBarCodeQuantity(quantity);
    }
  }

  void _reset(BarcodeController barCodeController) {
    quantityController.text = '4';
    barCodeController.setBarCodeQuantity(4);
  }

  Future<void> _download(BarcodeController barCodeController, int quantity) async {
    await barCodeController.barCodeDownload(Get.context!, widget.product!.id, quantity);
    _launchUrl(Uri.parse(barCodeController.printBarCode!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('bar_code_generator', context)),
      body: Consumer<BarcodeController>(
        builder: (context, barCodeController, _) => ValueListenableBuilder<TextEditingValue>(
          valueListenable: quantityController,
          builder: (context, written, _) {
            final int? quantity = int.tryParse(written.text);

            return Column(children: [
              Expanded(
                child: CustomScrollView(slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    sliver: SliverToBoxAdapter(child: _askHowMany(barCodeController, quantity)),
                  ),
                  if (barCodeController.barCodeQuantity > 0)
                    SliverToBoxAdapter(
                      child: LavkooSectionTitleWidget(
                        title: getTranslated('labels_to_print', context)!,
                        trailing: LavkooPillWidget(text: '${barCodeController.barCodeQuantity}', color: LavkooPalette.of(context).primary),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverGrid.builder(
                      itemCount: barCodeController.barCodeQuantity,
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 210,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent: 158,
                      ),
                      itemBuilder: (context, index) => _BarcodeLabel(product: widget.product!),
                    ),
                  ),
                ]),
              ),
              LavkooBottomBarWidget(children: [
                OutlinedButton(
                  onPressed: () => _reset(barCodeController),
                  child: Text(getTranslated('reset', context) ?? ''),
                ),
                LavkooBusyButtonWidget(
                  text: getTranslated('download', context) ?? '',
                  icon: Icons.download_rounded,
                  isBusy: barCodeController.isGetting,
                  onPressed: quantity == null ? null : () => _download(barCodeController, quantity),
                ),
              ]),
            ]);
          },
        ),
      ),
    );
  }

  Widget _askHowMany(BarcodeController barCodeController, int? quantity) {
    return LavkooGroupWidget(
      title: widget.product!.name ?? getTranslated('product_name', context)!,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LavkooFactWidget(name: getTranslated('code', context)!, value: '${widget.product!.code}'),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: quantity == null ? null : (_) => _generate(barCodeController, quantity),
              decoration: InputDecoration(
                labelText: getTranslated('labels_count', context) ?? getTranslated('qty', context),
                helperText: getTranslated('maximum_quantity_270', context),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 52,
            child: FilledButton.tonal(
              onPressed: quantity == null ? null : () => _generate(barCodeController, quantity),
              child: Text(getTranslated('show_labels', context) ?? ''),
            ),
          ),
        ]),
      ]),
    );
  }

  Future<void> _launchUrl(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }
}

/// A label as it comes out of the printer: dark ink on white, in every look.
class _BarcodeLabel extends StatelessWidget {
  const _BarcodeLabel({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    const LavkooPalette ink = LavkooPalette.light;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ink.surface,
        borderRadius: BorderRadius.circular(LavkooShape.inner),
        border: Border.all(color: LavkooPalette.of(context).border),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(AppConstants.companyName, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 12, color: ink.text)),
        Text(product.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 12, color: ink.mutedText)),
        Text(PriceConverter.convertPrice(context, product.unitPrice), maxLines: 1,
            style: robotoBold.copyWith(fontSize: 13, color: ink.text)),
        const SizedBox(height: 8),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: BarcodeWidget(
              data: 'code : ${product.code}',
              color: ink.text,
              style: robotoRegular.copyWith(fontSize: 12, color: ink.text),
              barcode: Barcode.code128(),
            ),
          ),
        ),
      ]),
    );
  }
}
