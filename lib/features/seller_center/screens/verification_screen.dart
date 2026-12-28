import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/verification_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/status_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/submit_document_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// KYC: what the seller has submitted, what each document's review said, and
/// what is still outstanding before payouts unlock.
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  @override
  void initState() {
    Provider.of<SellerCenterController>(context, listen: false).getVerification();
    super.initState();
  }

  void _submit([String? documentType]) => showLavkooSheet<void>(context, (_) => SubmitDocumentSheetWidget(documentType: documentType));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('verification', context)),
      bottomNavigationBar: LavkooBottomBarWidget(children: [
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.upload_file_rounded, size: 20),
          label: Text(getTranslated('submit_document', context)!),
        ),
      ]),
      body: RefreshIndicator(
        onRefresh: () => Provider.of<SellerCenterController>(context, listen: false).getVerification(),
        child: Consumer<SellerCenterController>(builder: (context, sellerCenter, _) {
          final VerificationStatusModel? verification = sellerCenter.verification;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: verification == null
                ? [LavkooUnreadWidget(
                    why: sellerCenter.whyNotRead('verification'),
                    again: sellerCenter.getVerification,
                    waiting: const LavkooBonesWidget(height: 96, count: 5, padding: EdgeInsets.zero),
                  )]
                : _parts(context, verification),
          );
        }),
      ),
    );
  }

  List<Widget> _parts(BuildContext context, VerificationStatusModel verification) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return [
      LavkooGroupWidget(
        title: getTranslated('verification_status', context)!,
        trailing: StatusPillWidget(status: verification.overallStatus),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              getTranslated(
                  verification.kycRequiredForPayout ? 'kyc_required_for_payout_note' : 'verification_note', context)!,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: palette.mutedText)),
          if (verification.statusByMarket.length > 1) ...[
            const Divider(height: 24),
            for (final MapEntry<String, String> standing in verification.statusByMarket.entries)
              LavkooFactWidget(
                name: MarketOfARowWidget.nameOf(standing.key, context),
                valueWidget: StatusPillWidget(status: standing.value),
              ),
          ],
        ]),
      ).animateSectionEntrance(index: 0),
      if (verification.outstandingDocuments.isNotEmpty)
        LavkooRowsWidget(title: getTranslated('required_documents', context), children: [
          for (final String type in verification.outstandingDocuments)
            LavkooRowWidget(
              icon: Icons.note_add_outlined,
              color: palette.warning,
              title: getTranslated(type, context) ?? type.replaceAll('_', ' '),
              note: getTranslated('not_sent_yet', context),
              onTap: () => _submit(type),
            ),
        ]).animateSectionEntrance(index: 1),
      if (verification.documents.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.receipt,
          title: getTranslated('no_document_submitted_yet', context)!,
          note: getTranslated('no_document_submitted_yet_note', context),
        )
      else ...[
        LavkooSectionTitleWidget(
          title: getTranslated('submitted_documents', context)!,
          padding: const EdgeInsetsDirectional.only(start: 4, top: 8, bottom: 10),
        ),
        for (final (int index, VerificationDocumentModel document) in verification.documents.indexed)
          _DocumentCardWidget(
            document: document,
            market: MarketOfARowWidget.lineOf(
                offered: verification.markets, country: document.country, context: context),
          ).animateListEntrance(index),
      ],
    ];
  }
}

class _DocumentCardWidget extends StatelessWidget {
  final VerificationDocumentModel document;

  /// The market it was sent for, as the list writes it.
  final String? market;
  const _DocumentCardWidget({required this.document, this.market});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(getTranslated(document.documentType ?? '', context) ?? (document.documentType ?? '').replaceAll('_', ' '),
                style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
          ),
          const SizedBox(width: 10),
          StatusPillWidget(status: document.status),
        ]),
        for (final String line in [
          if (market != null) market!,
          if (document.documentNumber?.isNotEmpty ?? false) document.documentNumber!,
          if (document.expiresAt != null)
            '${getTranslated('expires_at', context)}: ${DayNames.day(context, document.expiresAt)}',
        ])
          Text(line, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.6, color: palette.mutedText)),
        // The reason a document was turned down is what tells a seller how to fix the next one.
        if (document.status == 'rejected' && document.rejectionReason != null) ...[
          const SizedBox(height: 10),
          LavkooNoticeWidget(
            icon: Icons.info_outline_rounded,
            color: palette.error,
            margin: EdgeInsets.zero,
            child: Text(document.rejectionReason!),
          ),
        ],
      ]),
    );
  }
}
