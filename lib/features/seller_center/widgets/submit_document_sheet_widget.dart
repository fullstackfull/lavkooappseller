import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/paper_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/passport_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// Sends one paper of the shop: a picture of it in the frame of a card, which paper it is, and its number
/// where it has one.
class SubmitDocumentSheetWidget extends StatefulWidget {
  const SubmitDocumentSheetWidget({super.key, this.documentType});

  /// The document it is opened for, where it is opened for one.
  final String? documentType;

  @override
  State<SubmitDocumentSheetWidget> createState() =>
      _SubmitDocumentSheetWidgetState();
}

class _SubmitDocumentSheetWidgetState extends State<SubmitDocumentSheetWidget> {
  static const List<String> _usualPapers = <String>[
    'identity',
    'business_license'
  ];

  final TextEditingController _numberController = TextEditingController();
  late String? _documentType = widget.documentType;
  String? _market;
  bool _lacksMarket = false;

  @override
  void initState() {
    super.initState();
    // The picked file lives on the shared controller, and a sheet dismissed by
    // swiping leaves it behind. Clearing on open means a new submission never
    // silently carries the file someone abandoned last time.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SellerCenterController>().setPickedDocument(null);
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
      maxHeight: AppConstants.imageGreatestSide,
      maxWidth: AppConstants.imageGreatestSide,
    );
    if (picked != null && mounted) {
      context.read<SellerCenterController>().setPickedDocument(picked);
    }
  }

  /// The papers this shop is asked for. The list starts as the usual ones and is replaced once the server's
  /// own has arrived, so what was chosen may be on it no more.
  List<String> _papersOf(SellerCenterController sellerCenter) {
    final List<String> asked =
        sellerCenter.verification?.requiredDocuments ?? const <String>[];
    final List<String> papers = asked.isEmpty ? _usualPapers : asked;
    if (!papers.contains(_documentType)) _documentType = papers.first;

    return papers;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SellerCenterController>(builder:
        (BuildContext context, SellerCenterController sellerCenter, _) {
      final List<String> papers = _papersOf(sellerCenter);
      final MarketsOnOffer? markets = sellerCenter.verification?.markets;
      final String? market = _market ?? markets?.firstChoice;

      return LavkooSheetWidget(
        title: getTranslated('submit_document', context)!,
        actions: <Widget>[
          CustomButtonWidget(
            isLoading: sellerCenter.isSubmitting,
            btnTxt: getTranslated('submit', context),
            onTap: () => _submit(sellerCenter, markets, market),
          ),
        ],
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooFieldWidget(
                name: getTranslated('picture_of_the_document', context)!,
                media: 'vendor_document',
                child: PaperFrameWidget(
                  picked: sellerCenter.pickedDocument,
                  onPick: _pickDocument,
                  onRemove: () => sellerCenter.setPickedDocument(null),
                ),
              ),
              LavkooFieldWidget(
                name: getTranslated('document_type', context)!,
                child: LavkooListFieldWidget<String>(
                  choices: <String, String>{
                    for (final String paper in papers)
                      paper: nameOfThePaper(context, paper)
                  },
                  chosen: _documentType,
                  onChosen: (String? value) =>
                      setState(() => _documentType = value),
                ),
              ),
              MarketOfARowWidget(
                offered: markets,
                chosen: market,
                onChanged: (String? value) => setState(() {
                  _market = value;
                  _lacksMarket = false;
                }),
                help: 'this_document_counts_for_the_payouts_of_this_market',
              ),
              if (_lacksMarket)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(getTranslated('choose_the_market', context)!,
                      style: LavkooType.note
                          .copyWith(color: LavkooPalette.of(context).error)),
                ),
              LavkooFieldWidget(
                name: getTranslated('document_number', context)!,
                margin: EdgeInsets.zero,
                child: TextField(
                  controller: _numberController,
                  decoration: InputDecoration(
                      hintText: getTranslated('optional', context)),
                ),
              ),
            ]),
      );
    });
  }

  Future<void> _submit(SellerCenterController sellerCenter,
      MarketsOnOffer? markets, String? market) async {
    if ((markets?.asksForOne ?? false) && market == null) {
      setState(() => _lacksMarket = true);
      return;
    }
    final bool isSent = await sellerCenter.submitVerificationDocument(
      documentType: _documentType!,
      documentNumber: _numberController.text.trim(),
      market: market,
    );
    if (isSent && mounted) Navigator.pop(context);
  }
}
