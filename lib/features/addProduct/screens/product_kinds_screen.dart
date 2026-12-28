import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attribute_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/chapter_part_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/file_sorts_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/kinds_price_list_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_file_slot_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/shade_arches_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/ai_variation_model.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_pen_widget.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The third chapter: in what it differs. A thing has its shades, its sizes and a price list of all that comes of them; a
/// file has its sorts, and what may be seen of it before it is bought.
class ProductKindsScreen extends StatelessWidget {
  const ProductKindsScreen({super.key, required this.draft});

  final ProductDraft draft;

  VariationController get _kinds => draft.kinds;
  DigitalProductController get _files => draft.files;
  bool get _isOn => draft.form.isAttributeActive;

  @override
  Widget build(BuildContext context) => ProductChapterFrameWidget(
        draft: draft,
        chapter: ProductChapter.kinds,
        builder: (BuildContext context, PlaceOfPart at) => <Widget>[
          _question(context),
          LavkooGrowWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: draft.isPhysical
                  ? _isOn
                      ? _ofAThing(context, at)
                      : <Widget>[_oneKind(context)]
                  : _ofAFile(context, at),
            ),
          ),
        ],
      );

  Widget _question(BuildContext context) => LavkooPaneWidget(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
        child: LavkooSwitchFieldWidget(
          title: getTranslated(
              draft.isPhysical
                  ? 'comes_in_shades_or_sizes'
                  : 'comes_in_several_files',
              context)!,
          note:
              getTranslated('enable_and_manage_different_variations', context),
          value: _isOn,
          isStrong: true,
          onChanged: (bool isOn) =>
              draft.form.setIsAttributeActive(isOn, notify: true),
        ),
      );

  /// One bottle in one niche: that is all there is to say of a product without kinds.
  Widget _oneKind(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
      child: Column(children: <Widget>[
        const LavkooNicheWidget(
          width: 132,
          height: 164,
          child: LavkooBottleWidget(
              bottle: LavkooBottle.round,
              level: .82,
              state: LavkooLevel.plenty,
              height: 118),
        ),
        const SizedBox(height: 18),
        Text(getTranslated('comes_in_one_kind', context)!,
            textAlign: TextAlign.center,
            style: LavkooType.title.copyWith(color: palette.text)),
        const SizedBox(height: 5),
        Text(getTranslated('comes_in_one_kind_note', context)!,
            textAlign: TextAlign.center,
            style: LavkooType.note
                .copyWith(height: 1.5, color: palette.mutedText)),
      ]),
    );
  }

  List<Widget> _ofAThing(BuildContext context, PlaceOfPart at) {
    if (_kinds.whyNotRead() case final String why) {
      return <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: LavkooUnreadWidget(
              why: why, again: () => draft.readTheKinds(context)),
        ),
      ];
    }

    return <Widget>[
      ChapterPartWidget(
        title: getTranslated('its_shades', context)!,
        note: getTranslated('here_you_setup_color_wise_variations', context),
        pen: (Widget name) => _pen(context, name),
        children: <Widget>[_shades(context, at)],
      ),
      ChapterPartWidget(
        title: getTranslated('other_attributes', context)!,
        note:
            getTranslated('here_you_can_setup_the_product_attribute', context),
        children: _attributes(context, at),
      ),
      if (_kinds.variantTypeList.isNotEmpty)
        ChapterPartWidget(
          title: getTranslated('variation_wise_price', context)!,
          note: getTranslated('every_kind_has_its_own_price', context),
          children: <Widget>[KindsPriceListWidget(draft: draft, at: at)],
        ),
    ];
  }

  Widget _shades(BuildContext context, PlaceOfPart at) {
    final AttributeModel? shades = _kinds.attributeList?.firstOrNull;
    if (shades == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooSwitchFieldWidget(
          title: getTranslated('comes_in_shades', context)!,
          value: shades.active,
          onChanged: (_) => _kinds.toggleAttribute(context, 0, draft.original),
        ),
        if (shades.active) ...<Widget>[
          const SizedBox(height: 14),
          at(ProductPart.shadePictures, ShadeArchesWidget(draft: draft)),
          if (draft.fault(ProductPart.shadePictures, context)
              case final String fault)
            LavkooFaultWidget(fault)
          else if (shades.variants.isEmpty &&
              draft.fault(ProductPart.options, context) != null)
            LavkooFaultWidget(draft.fault(ProductPart.options, context)!),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: MediaGuidanceWidget(
              of: 'product_color',
              style: LavkooType.note
                  .copyWith(color: LavkooPalette.of(context).mutedText),
            ),
          ),
        ],
      ],
    );
  }

  /// The first attribute is the shade, which has a place of its own.
  Iterable<(int, AttributeModel)> get _others =>
      (_kinds.attributeList ?? const <AttributeModel>[]).indexed.skip(1);

  List<Widget> _attributes(BuildContext context, PlaceOfPart at) {
    final AttributeModel? firstEmpty = _others
        .map(((int, AttributeModel) other) => other.$2)
        .where((AttributeModel attribute) =>
            attribute.active && attribute.variants.isEmpty)
        .firstOrNull;

    return <Widget>[
      Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
        for (final (int place, AttributeModel attribute) in _others)
          LavkooChipWidget(
            label: attribute.attribute.name ?? '',
            isChosen: attribute.active,
            onTap: () => _kinds.toggleAttribute(context, place, draft.original),
          ),
      ]),
      for (final (int place, AttributeModel attribute) in _others)
        if (attribute.active) ...<Widget>[
          const SizedBox(height: 18),
          if (attribute == firstEmpty)
            at(ProductPart.options, const SizedBox.shrink()),
          ProductNamesFieldWidget(
            key: ObjectKey(attribute),
            label: attribute.attribute.name ?? '',
            placeholder: getTranslated('add_an_option_of', context),
            controller: attribute.controller,
            names: <String>[
              for (final String? option in attribute.variants) option ?? '',
            ],
            fault: attribute.variants.isEmpty
                ? draft.fault(ProductPart.options, context)
                : null,
            margin: EdgeInsets.zero,
            onAdded: (String option) =>
                _kinds.addVariant(context, place, option, draft.original, true),
            onRemoved: (int option) =>
                _kinds.removeVariant(context, place, option, draft.original),
          ),
        ],
    ];
  }

  Widget _pen(BuildContext context, Widget name) =>
      HelperPenWidget<AiVariationModel>(
        head: name,
        about: getTranslated('variations', context)!,
        whyNot: draft.whyTheHelperCannotBegin(context),
        asksAtOnce: draft.chaptersAskTheHelper && !draft.hasKinds,
        ask: () => draft.helper.generateVariationSetup(
            title: draft.nameFor(context),
            description: draft.descriptionFor(context)),
        facts: (AiVariationModel suggestion) => <SuggestedFact>[
          if (suggestion.data?.colors case final List<AiColors> colours
              when colours.isNotEmpty)
            (
              name: getTranslated('its_shades', context),
              words: listed(context, <String?>[
                for (final AiColors colour in colours) colour.name,
              ])
            ),
          for (final ChoiceAttributes attribute
              in suggestion.data?.choiceAttributes ??
                  const <ChoiceAttributes>[])
            (
              name: attribute.name,
              words: listed(context, attribute.values ?? <String>[])
            ),
        ],
        onTake: (AiVariationModel suggestion) => _kinds
          ..addAiAttribute(suggestion.data?.choiceAttributes, draft.original,
              suggestion.data?.genereateVariation)
          ..addAiColorVariation(suggestion.data?.colorsActive,
              suggestion.data?.colors ?? <AiColors>[], draft.original),
      );

  List<Widget> _ofAFile(BuildContext context, PlaceOfPart at) => <Widget>[
        if (_isOn)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: FileSortsWidget(draft: draft, at: at),
          )
        else if (draft.isAReadyFile)
          ChapterPartWidget(
            title: getTranslated('upload_file', context)!,
            note: getTranslated('the_file_the_customer_gets', context),
            children: <Widget>[
              at(ProductPart.theFile, _theFile(context)),
              _fits('digital_product'),
            ],
          ),
        ChapterPartWidget(
          title: getTranslated('upload_preview_file', context)!,
          note: getTranslated('a_look_inside_note', context),
          children: <Widget>[_lookInside(context), _fits('digital_preview')],
        ),
      ];

  Widget _fits(String media) => Builder(
        builder: (BuildContext context) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: MediaGuidanceWidget(
            of: media,
            otherwise: getTranslated('file_type_jpg_jpeg', context),
            style: LavkooType.note
                .copyWith(color: LavkooPalette.of(context).mutedText),
          ),
        ),
      );

  Widget _theFile(BuildContext context) {
    final String? kept = draft.original?.digitalFileReady;
    final String? picked = _files.selectedFileForImport?.path.split('/').last;
    final String? fault = draft.fault(ProductPart.theFile, context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ProductFileSlotWidget(
          label: getTranslated('choose_file', context)!,
          fileName: picked ?? (kept == null || kept.isEmpty ? null : kept),
          isFaulty: fault != null,
          onPick: _files.pickTheFile,
          onRemove:
              picked == null ? null : () => _files.setSelectedFileName(null),
        ),
        if (fault != null) LavkooFaultWidget(fault),
      ],
    );
  }

  Widget _lookInside(BuildContext context) {
    final bool isKept = !_files.isPreviewNull;
    final String? picked = _files.digitalProductPreview?.name;

    return ProductFileSlotWidget(
      label: getTranslated('choose_file', context)!,
      fileName: picked ??
          (isKept ? draft.original?.previewFileFullUrl?.key ?? '' : null),
      isBusy: _files.isPreviewLoading,
      onPick: _files.pickFileDigitalProductPreview,
      onRemove: () => picked != null || !isKept
          ? _files.deleteDigitalPreviewFile(null)
          : LavkooAskWidget.show(
              context,
              title: getTranslated('delete_this_file', context)!,
              note: getTranslated('delete_this_file_note', context)!,
              action: getTranslated('delete', context)!,
              onYes: () => _files.deleteDigitalPreviewFile(draft.original?.id),
            ),
    );
  }
}
