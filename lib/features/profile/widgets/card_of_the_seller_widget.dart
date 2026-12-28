import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/info_item_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The seller on a card of the house: their face, their name, how they are reached, and at its foot what the shop holds and brought in.
class CardOfTheSellerWidget extends StatelessWidget {
  const CardOfTheSellerWidget(
      {super.key, required this.seller, required this.onEdit});

  final ProfileInfoModel seller;
  final VoidCallback onEdit;

  static const double _face = 92;

  @override
  Widget build(BuildContext context) {
    final String name = '${seller.fName ?? ''} ${seller.lName ?? ''}'.trim();

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      onTap: onEdit,
      buttons: <Widget>[
        LavkooRoundButtonWidget(
          icon: Icons.edit_outlined,
          label: getTranslated('edit_profile', context)!,
          look: LavkooRoundLook.lamp,
          onTap: onEdit,
        ),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooFaceWidget(
                size: _face, name: name, address: seller.imageFullUrl?.path),
            const SizedBox(height: 14),
            LavkooNameText(name,
                maxLines: 2,
                style: LavkooType.words(
                        26, FontWeight.w800, LavkooPalette.dark.text)
                    .copyWith(height: 1.25)),
            const SizedBox(height: 6),
            Wrap(spacing: 18, runSpacing: 4, children: <Widget>[
              if (seller.phone?.isNotEmpty ?? false)
                _reached(Icons.phone_outlined, seller.phone!),
              if (seller.email?.isNotEmpty ?? false)
                _reached(Icons.mail_outline_rounded, seller.email!),
            ]),
            const SizedBox(height: 22),
            InfoItemWidget(seller: seller),
          ]),
    );
  }

  Widget _reached(IconData icon, String where) =>
      Row(mainAxisSize: MainAxisSize.min, spacing: 7, children: <Widget>[
        Icon(icon, size: 17, color: LavkooPalette.dark.mutedText),
        Flexible(
          child: Text(where,
              textDirection: TextDirection.ltr,
              style: LavkooType.note
                  .copyWith(color: LavkooPalette.dark.secondText)),
        ),
      ]);
}
