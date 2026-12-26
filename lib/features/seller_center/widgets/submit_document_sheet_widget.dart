import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Submit one KYC document: type, optional number and expiry, and an optional
/// photo of the document itself taken with the camera or picked from gallery.
class SubmitDocumentSheetWidget extends StatefulWidget {
  const SubmitDocumentSheetWidget({super.key, this.documentType});

  /// The document it is opened for, where it is opened for one.
  final String? documentType;

  @override
  State<SubmitDocumentSheetWidget> createState() => _SubmitDocumentSheetWidgetState();
}

class _SubmitDocumentSheetWidgetState extends State<SubmitDocumentSheetWidget> {
  final TextEditingController _numberController = TextEditingController();
  late String? _documentType = widget.documentType;
  String? _market;

  @override
  void initState() {
    super.initState();
    // The picked file lives on the shared controller, and a sheet dismissed by
    // swiping leaves it behind. Clearing on open means a new submission never
    // silently carries the file someone abandoned last time.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<SellerCenterController>(context, listen: false).setPickedDocument(null);
      }
    });
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _pickDocument(ImageSource source) async {
    final XFile? picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: AppConstants.imageQuality,
    );
    if (picked != null && mounted) {
      Provider.of<SellerCenterController>(context, listen: false).setPickedDocument(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SellerCenterController>(
      builder: (context, sellerCenter, _) {
        // The required set is server-configured, so the picker offers exactly what
        // this store asks for rather than a hardcoded list.
        final List<String> types = sellerCenter.verification?.requiredDocuments.isNotEmpty == true
            ? sellerCenter.verification!.requiredDocuments
            : const ['identity', 'business_license'];
        // The list can change under the sheet — it starts as the fallback and is
        // replaced once the server's required set arrives. A selection that is
        // no longer offered would assert inside DropdownButton, so it is
        // re-pointed at the first real option instead.
        if (_documentType == null || !types.contains(_documentType)) {
          _documentType = types.first;
        }
        final MarketsOnOffer? markets = sellerCenter.verification?.markets;
        final String? market = _market ?? markets?.firstChoice;

        return LavkooSheetWidget(
          title: getTranslated('submit_document', context)!,
          actions: [
            CustomButtonWidget(
              isLoading: sellerCenter.isSubmitting,
              btnTxt: getTranslated('submit', context),
              onTap: () => _submit(context, sellerCenter, markets, market),
            ),
          ],
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LavkooFieldWidget(
              name: getTranslated('document_type', context)!,
              child: LavkooListFieldWidget<String>(
                choices: <String, String>{for (final String type in types) type: getTranslated(type, context) ?? type.replaceAll('_', ' ')},
                chosen: _documentType,
                onChosen: (value) => setState(() => _documentType = value),
              ),
            ),
            MarketOfARowWidget(
              offered: markets,
              chosen: market,
              onChanged: (value) => setState(() => _market = value),
              help: 'this_document_counts_for_the_payouts_of_this_market',
            ),
            LavkooFieldWidget(
              name: getTranslated('document_number', context)!,
              child: TextField(
                controller: _numberController,
                decoration: InputDecoration(hintText: getTranslated('optional', context)),
              ),
            ),
            LavkooFieldWidget(
              name: getTranslated('picture_of_the_document', context)!,
              media: 'vendor_document',
              margin: EdgeInsets.zero,
              child: sellerCenter.pickedDocument == null
                  ? Row(children: [
                      for (final (ImageSource source, IconData icon, String name) in <(ImageSource, IconData, String)>[
                        (ImageSource.camera, Icons.photo_camera_outlined, 'camera'),
                        (ImageSource.gallery, Icons.image_outlined, 'gallery'),
                      ]) ...[
                        if (source == ImageSource.gallery) const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickDocument(source),
                            icon: Icon(icon, size: 20),
                            label: Text(getTranslated(name, context)!),
                          ),
                        ),
                      ],
                    ])
                  : LavkooCardWidget(
                      padding: const EdgeInsetsDirectional.only(start: 14),
                      child: Row(children: [
                        Icon(Icons.task_outlined, size: 20, color: LavkooPalette.of(context).success),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(sellerCenter.pickedDocument!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(fontSize: 14, color: LavkooPalette.of(context).text)),
                        ),
                        IconButton(
                          tooltip: getTranslated('delete', context),
                          onPressed: () => sellerCenter.setPickedDocument(null),
                          icon: Icon(Icons.close_rounded, size: 20, color: LavkooPalette.of(context).error),
                        ),
                      ]),
                    ),
            ),
          ]),
        );
      },
    );
  }

  Future<void> _submit(BuildContext context, SellerCenterController sellerCenter, MarketsOnOffer? markets,
      String? market) async {
    if (_documentType == null) {
      showCustomSnackBarWidget(getTranslated('document_type', context), context);
      return;
    }
    if (markets != null && markets.asksForOne && market == null) {
      showCustomSnackBarWidget(getTranslated('choose_the_market', context), context);
      return;
    }
    final bool submitted = await sellerCenter.submitVerificationDocument(
      documentType: _documentType!,
      documentNumber: _numberController.text.trim(),
      market: market,
    );
    if (submitted && context.mounted) {
      Navigator.pop(context);
    }
  }
}
