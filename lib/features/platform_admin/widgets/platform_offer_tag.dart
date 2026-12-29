import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_life_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_tag_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// An offer as the tag that hangs on its shelf: what kind it is, its name, its picture and its days. It is lit only
/// while the offer is on.
class PlatformOfferTag extends StatelessWidget {
  const PlatformOfferTag({
    super.key,
    required this.title,
    required this.kind,
    this.picture,
    this.picked,
    this.isOn = false,
    this.from,
    this.until,
    this.isLarge = false,
    this.facts = const <String>[],
    this.below = const <Widget>[],
  });

  final String title;
  final String kind;
  final String? picture;

  /// The one just chosen, in place of the one the server has.
  final PlatformPickedPicture? picked;
  final bool isOn;
  final DateTime? from;
  final DateTime? until;
  final bool isLarge;
  final List<String> facts;
  final List<Widget> below;

  static const double _tall = 128;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformTagWidget(
      isLit: isOn,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (picked != null || (picture?.isNotEmpty ?? false)) ...<Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(LavkooShape.inner),
                child: SizedBox(
                  height: isLarge ? _tall * 1.2 : _tall,
                  child: picked != null
                      ? Image.memory(picked!.bytes, fit: BoxFit.cover)
                      : PlatformPicture(
                          address: picture,
                          size: _tall,
                          width: double.infinity,
                          isBare: true),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Wrap(
                spacing: 10,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(PlatformAdminTexts.offerKind(context, kind),
                      style: LavkooType.small.copyWith(color: palette.accent)),
                  PlatformAdminTag(
                    label: PlatformAdminTexts.onOrOff(context, isOn: isOn),
                    color: isOn ? palette.success : palette.mutedText,
                  ),
                ]),
            const SizedBox(height: 4),
            LavkooNameText(
                title.isEmpty ? getTranslated('name', context)! : title,
                style: LavkooType.words(isLarge ? 21 : 17, FontWeight.w800,
                        title.isEmpty ? palette.mutedText : palette.text)
                    .copyWith(height: 1.35)),
            for (final String fact in facts)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(fact,
                    style: LavkooType.note
                        .copyWith(height: 1.5, color: palette.secondText)),
              ),
            if (from != null && until != null) ...<Widget>[
              const SizedBox(height: 12),
              LavkooLifeWidget(from: from, to: until, isQuiet: !isOn),
            ],
            ...below,
          ]),
    );
  }
}
