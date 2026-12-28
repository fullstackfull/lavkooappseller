import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/verification_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/passport_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/sent_paper_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/submit_document_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Whether the shop is verified: its passport with a place for every paper that is asked for, and what was
/// sent with what each review said.
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  @override
  void initState() {
    context.read<SellerCenterController>().getVerification();
    super.initState();
  }

  void _submit([String? documentType]) => showLavkooSheet<void>(
      context, (_) => SubmitDocumentSheetWidget(documentType: documentType));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('verification', context)),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.upload_file_rounded, size: 20),
          label: Text(getTranslated('submit_document', context)!),
        ),
      ]),
      body: RefreshIndicator(
        onRefresh: () =>
            context.read<SellerCenterController>().getVerification(),
        child: Consumer<SellerCenterController>(builder:
            (BuildContext context, SellerCenterController sellerCenter, _) {
          final VerificationStatusModel? verification =
              sellerCenter.verification;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 6, bottom: 24),
            children: verification == null
                ? <Widget>[
                    LavkooUnreadWidget(
                      why: sellerCenter.whyNotRead('verification'),
                      again: sellerCenter.getVerification,
                      waiting: const Column(children: <Widget>[
                        LavkooBonesWidget(of: LavkooBones.stage, height: 340),
                        LavkooBonesWidget(of: LavkooBones.row, count: 3),
                      ]),
                    )
                  ]
                : _parts(context, verification),
          );
        }),
      ),
    );
  }

  List<Widget> _parts(
      BuildContext context, VerificationStatusModel verification) {
    return <Widget>[
      PassportWidget(verification: verification, onSend: _submit),
      if (verification.documents.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.receipt,
          title: getTranslated('no_document_submitted_yet', context)!,
          note: getTranslated('no_document_submitted_yet_note', context),
        )
      else ...<Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('submitted_documents', context)!),
        for (final VerificationDocumentModel document in verification.documents)
          SentPaperWidget(
            document: document,
            market: MarketOfARowWidget.lineOf(
                offered: verification.markets,
                country: document.country,
                context: context),
          ),
      ],
    ];
  }
}
