import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/controllers/brand_claim_controller.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/domain/models/brand_claim_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';

/// Which brands this shop sells under, and what has been done about each.
///
/// Built around the question a seller has — which of my brands is going to be a
/// problem — rather than around the claims table. Brands needing action come
/// first; the rest are there but not shouting.
class BrandClaimsScreen extends StatefulWidget {
  const BrandClaimsScreen({super.key});

  @override
  State<BrandClaimsScreen> createState() => _BrandClaimsScreenState();
}

class _BrandClaimsScreenState extends State<BrandClaimsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<BrandClaimController>(context, listen: false).load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('brands', context)),
      body: Consumer<BrandClaimController>(
        builder: (context, brands, _) {
          if (brands.isLoading && brands.exposure.isEmpty && brands.claims.isEmpty) {
            return const LavkooBonesWidget(height: 130, count: 4, padding: EdgeInsets.fromLTRB(16, 8, 16, 0));
          }

          if (brands.exposure.isEmpty && brands.whyNotRead() != null) {
            return LavkooUnreadWidget(why: brands.whyNotRead(), again: brands.load);
          }

          if (brands.exposure.isEmpty) {
            return const NoDataScreen(title: 'you_do_not_sell_under_any_brand', scene: LavkooScene.shelf);
          }

          final List<BrandExposureModel> ordered = [
            ...brands.brandsNeedingAction,
            ...brands.exposure.where((brand) => !brand.needsAction),
          ];

          return RefreshIndicator(
            onRefresh: brands.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                LavkooNoticeWidget(
                  icon: Icons.info_outline_rounded,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Text(getTranslated(
                      brands.enforcing ? 'brand_enforcement_is_on' : 'brand_enforcement_is_off', context) ?? ''),
                ),
                for (final (int index, BrandExposureModel brand) in ordered.indexed)
                  _brand(brands, brand).animateListEntrance(index),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _brand(BrandClaimController brands, BrandExposureModel brand) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final BrandClaimModel? claim = brands.claimFor(brand.brandId);
    final Color tone = brand.needsAction ? palette.warning : palette.success;
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText);

    final List<Widget> actions = [
      if (claim != null && claim.isEditable && claim.documents.isNotEmpty)
        FilledButton(
          onPressed: brands.isBusy ? null : () => brands.submit(claim.id),
          child: Text(getTranslated('send_for_review', context) ?? ''),
        ),
      if (claim == null || claim.isEditable)
        OutlinedButton(
          onPressed: brands.isBusy ? null : () => _openClaimSheet(brands, brand, claim),
          child: Text(getTranslated(claim == null ? 'claim_this_brand' : 'edit_claim', context) ?? ''),
        ),
      if (claim != null && claim.isPending)
        TextButton(
          onPressed: brands.isBusy ? null : () => brands.withdraw(claim.id),
          child: Text(getTranslated('take_it_back', context) ?? ''),
        ),
    ];

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(brand.brandName ?? '#${brand.brandId}',
                style: robotoBold.copyWith(fontSize: 16.5, color: palette.text)),
          ),
          const SizedBox(width: 10),
          LavkooPillWidget(text: '${brand.products} ${getTranslated('listings', context) ?? ''}', color: palette.primary),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(brand.needsAction ? Icons.gpp_maybe_outlined : Icons.verified_user_outlined, size: 20, color: tone),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              getTranslated(
                  brand.needsAction
                      ? (brands.enforcing ? 'these_listings_are_blocked' : 'somebody_else_holds_this_brand')
                      : 'you_may_list_under_this_brand',
                  context) ?? '',
              style: robotoMedium.copyWith(fontSize: 13.5, height: 1.5, color: tone),
            ),
          ),
        ]),
        if (claim != null) ...[
          const Divider(height: 29),
          LavkooFactWidget(
            name: getTranslated('your_claim', context) ?? '',
            value: getTranslated('claim_status_${claim.status}', context) ?? claim.status,
            isStrong: true,
          ),
          LavkooFactWidget(
            name: getTranslated('you_are_the', context) ?? '',
            value: getTranslated('claim_type_${claim.claimType}', context) ?? claim.claimType,
          ),
          if (claim.documents.isNotEmpty)
            LavkooFactWidget(name: getTranslated('documents_attached', context) ?? '', value: '${claim.documents.length}'),
          if (claim.reviewNote != null && claim.reviewNote!.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(claim.reviewNote!, style: quiet)),
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(children: [
            for (final (int index, Widget action) in actions.indexed) ...[
              if (index > 0) const SizedBox(width: 10),
              Expanded(flex: action is FilledButton ? 3 : 2, child: action),
            ],
          ]),
        ],
      ]),
    );
  }

  Future<void> _openClaimSheet(
    BrandClaimController brands,
    BrandExposureModel brand,
    BrandClaimModel? existing,
  ) async {
    final TextEditingController statement = TextEditingController(text: existing?.statement ?? '');
    String claimType = existing?.claimType ?? 'owner';

    await showLavkooSheet<void>(
      context,
      (_) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final LavkooPalette palette = LavkooPalette.of(sheetContext);
          final TextStyle quiet = robotoRegular.copyWith(fontSize: 13.5, height: 1.5, color: palette.mutedText);

          return LavkooSheetWidget(
            title: brand.brandName ?? '#${brand.brandId}',
            actions: [
              FilledButton(
                onPressed: () async {
                  await brands.saveClaim(
                    brandId: brand.brandId,
                    claimType: claimType,
                    statement: statement.text.trim(),
                  );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                },
                child: Text(getTranslated('save', context) ?? ''),
              ),
            ],
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(getTranslated('a_person_reviews_this_claim', context) ?? '', style: quiet),
              const SizedBox(height: 20),

              Text(getTranslated('you_are_the', context) ?? '',
                  style: robotoBold.copyWith(fontSize: 14, color: palette.text)),
              const SizedBox(height: 10),
              LavkooChoicesWidget<String>(
                padding: EdgeInsets.zero,
                choices: {
                  for (final String type in const ['owner', 'authorized_reseller', 'distributor'])
                    type: getTranslated('claim_type_$type', context) ?? type,
                },
                chosen: claimType,
                onChosen: (value) => setSheetState(() => claimType = value),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: statement,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: getTranslated('explain_the_relationship', context) ?? '',
                  alignLabelWithHint: true,
                ),
              ),

              if (existing != null && existing.isEditable) ...[
                const SizedBox(height: 24),
                Text(getTranslated('evidence', context) ?? '',
                    style: robotoBold.copyWith(fontSize: 14, color: palette.text)),
                const SizedBox(height: 4),
                Text(getTranslated('a_claim_needs_at_least_one_document', context) ?? '', style: quiet),
                MediaGuidanceWidget(of: 'brand_document', style: quiet),
                const SizedBox(height: 8),

                for (final document in existing.documents)
                  Row(children: [
                    Icon(Icons.description_outlined, size: 20, color: palette.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${getTranslated(document.documentType, context) ?? document.documentType}'
                        '${document.originalName == null ? '' : ' · ${document.originalName}'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: 14, color: palette.text),
                      ),
                    ),
                    IconButton(
                      tooltip: getTranslated('delete', context),
                      icon: Icon(Icons.close_rounded, size: 20, color: palette.mutedText),
                      onPressed: () async {
                        await brands.removeDocument(existing.id, document.id);
                        if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                      },
                    ),
                  ]),

                for (final String type in const ['trademark_certificate', 'authorization_letter', 'invoice'])
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => _pickAndAttach(sheetContext, brands, existing.id, type),
                      icon: const Icon(Icons.attach_file_rounded, size: 18),
                      label: Text(getTranslated('add_$type', context) ?? type),
                    ),
                  ),
              ],
            ]),
          );
        },
      ),
    );

    statement.dispose();
  }

  Future<void> _pickAndAttach(
    BuildContext sheetContext,
    BrandClaimController brands,
    int claimId,
    String documentType,
  ) async {
    final FilePickerResult? picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );

    final PlatformFile? file = picked?.files.firstOrNull;
    if (file == null || file.bytes == null) return;

    await brands.attachDocument(
      claimId,
      documentType,
      MultipartFile.fromBytes(file.bytes!, filename: file.name),
    );

    // Closed rather than refreshed in place: the sheet was opened with a claim
    // that has since changed, and reopening it shows the new state rather than
    // patching the old one.
    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
  }
}
