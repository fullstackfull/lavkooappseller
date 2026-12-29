import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/controllers/brand_claim_controller.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/domain/models/brand_claim_models.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/widgets/papers_of_a_claim_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The letter being written: what the shop is to the brand, how that came about, and the papers that prove it. It is saved first, takes
/// its papers then, and goes to the platform from the same place.
class ClaimSheetWidget extends StatefulWidget {
  const ClaimSheetWidget({super.key, required this.brand});

  final BrandExposureModel brand;

  @override
  State<ClaimSheetWidget> createState() => _ClaimSheetWidgetState();
}

class _ClaimSheetWidgetState extends State<ClaimSheetWidget> {
  static const Map<String, IconData> _kinds = <String, IconData>{
    'owner': Icons.verified_user_outlined,
    'authorized_reseller': Icons.handshake_outlined,
    'distributor': Icons.local_shipping_outlined,
  };

  late final BrandClaimController _brands =
      Provider.of<BrandClaimController>(context, listen: false);
  late final TextEditingController _statement =
      TextEditingController(text: _claim?.statement ?? '');
  late String _claimType = _claim?.claimType ?? _kinds.keys.first;
  String? _whyNot;

  BrandClaimModel? get _claim => _brands.claimFor(widget.brand.brandId);

  /// Whether what stands here is what the platform holds.
  bool get _isSaved =>
      _claim?.claimType == _claimType &&
      (_claim?.statement ?? '') == _statement.text.trim();

  @override
  void dispose() {
    _statement.dispose();
    super.dispose();
  }

  String _said(String key) => getTranslated(key, context) ?? '';

  void _refused(String why) {
    if (mounted) setState(() => _whyNot = why);
  }

  void _again() => setState(() => _whyNot = null);

  Future<void> _save() async {
    _again();
    FocusScope.of(context).unfocus();
    await _brands.saveClaim(
      brandId: widget.brand.brandId,
      claimType: _claimType,
      statement: _statement.text.trim(),
      onRefused: _refused,
    );
  }

  Future<void> _send() async {
    _again();
    final bool isSent = await _brands.submit(_claim!.id, onRefused: _refused);
    if (!isSent || !mounted) return;
    LavkooHaptics.success();
    Navigator.of(context).pop();
  }

  Future<void> _add(String kind) async {
    _again();
    final FilePickerResult? picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    final PlatformFile? file = picked?.files.firstOrNull;
    if (file?.bytes == null || !mounted) return;

    await _brands.attachDocument(
      _claim!.id,
      kind,
      MultipartFile.fromBytes(file!.bytes!, filename: file.name),
      onRefused: _refused,
    );
  }

  Future<void> _remove(BrandClaimDocumentModel paper) => LavkooAskWidget.show(
        context,
        title: _said('claim_remove_paper'),
        note: paper.originalName ?? _said(paper.documentType),
        action: _said('delete'),
        onYes: () =>
            _brands.removeDocument(_claim!.id, paper.id, onRefused: _refused),
      );

  @override
  Widget build(BuildContext context) {
    final BrandClaimController brands =
        Provider.of<BrandClaimController>(context);
    final bool hasPapers = _claim?.documents.isNotEmpty ?? false;

    return LavkooSheetWidget(
      title: widget.brand.nameOrNumber,
      above: _news(hasPapers),
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: _said(_isSaved ? 'send_for_review' : 'save'),
          isBusy: brands.isBusy,
          onPressed: !_isSaved
              ? _save
              : hasPapers
                  ? _send
                  : null,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(_said('a_person_reviews_this_claim'),
              style: LavkooType.note
                  .copyWith(color: LavkooPalette.of(context).mutedText)),
          const SizedBox(height: 18),
          Text(_said('claim_what_are_you'),
              style: LavkooType.label
                  .copyWith(color: LavkooPalette.of(context).text)),
          const SizedBox(height: 10),
          for (final MapEntry<String, IconData> kind in _kinds.entries)
            _Kind(
              icon: kind.value,
              name: _said('claim_type_${kind.key}'),
              note: _said('claim_type_${kind.key}_note'),
              isChosen: kind.key == _claimType,
              onTap: () => setState(() => _claimType = kind.key),
            ),
          const SizedBox(height: 14),
          LavkooFieldWidget(
            name: _said('explain_the_relationship'),
            margin: const EdgeInsets.only(bottom: 22),
            child: TextField(
              controller: _statement,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                  counterText: '', hintText: _said('claim_statement_hint')),
            ),
          ),
          PapersOfAClaimWidget(
              claim: _claim,
              isBusy: brands.isBusy,
              onAdd: _add,
              onRemove: _remove),
        ],
      ),
    );
  }

  /// What stands in the way of the button, said right over it.
  Widget? _news(bool hasPapers) {
    final LavkooPalette palette = LavkooPalette.of(context);
    if (_whyNot case final String why) {
      return Text(why, style: LavkooType.small.copyWith(color: palette.error));
    }
    return _isSaved && !hasPapers
        ? Text(_said('a_claim_needs_at_least_one_document'),
            style: LavkooType.small.copyWith(color: palette.warning))
        : null;
  }
}

/// One of the things a shop can be to a brand, in a sentence.
class _Kind extends StatelessWidget {
  const _Kind(
      {required this.icon,
      required this.name,
      required this.note,
      required this.isChosen,
      required this.onTap});

  final IconData icon;
  final String name;
  final String note;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isChosen,
      child: LavkooPressWidget(
        onTap: () {
          LavkooHaptics.selection();
          onTap();
        },
        child: AnimatedContainer(
          duration: LavkooMotion.of(context).duration,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: isChosen ? palette.fill : null,
            borderRadius: BorderRadius.circular(LavkooShape.inner),
            border: Border.all(
                color: isChosen ? palette.accent : palette.border,
                width: isChosen ? 1.6 : 1),
          ),
          child: Row(children: <Widget>[
            Icon(icon,
                size: 24, color: isChosen ? palette.text : palette.mutedText),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name,
                      style:
                          LavkooType.words(15, FontWeight.w700, palette.text)),
                  Text(note,
                      style:
                          LavkooType.note.copyWith(color: palette.mutedText)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
