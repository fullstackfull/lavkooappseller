import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/door_of_the_shop.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// An opened letter of the marketplace: who wrote and when, its picture, its words, and the way to the
/// shop as customers see it. A letter without words of its own is the one about the new look of the
/// website.
class NotificationDialog extends StatelessWidget {
  const NotificationDialog(
      {super.key,
      required this.title,
      required this.subTitle,
      this.description,
      this.imageUrl});

  final String title;

  /// When it was sent, as the server writes it.
  final String subTitle;
  final String? description;
  final String? imageUrl;

  bool get _hasWords => description?.isNotEmpty ?? false;

  Future<void> _visitTheShop(BuildContext context) async {
    final ShopController shops = context.read<ShopController>();
    if (shops.shopModel == null) await shops.getShopInfo();
    if (context.mounted) {
      await openOutside(
          context, (shops.shopModel ?? ShopModel()).pageOnTheWebsite);
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: lavkooApart(title),
      actions: <Widget>[
        FilledButton(
            onPressed: () => _visitTheShop(context),
            child: Text(getTranslated('visit', context)!)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(spacing: 8, children: <Widget>[
            Text(AppConstants.companyName,
                style: LavkooType.label.copyWith(color: palette.warning)),
            Expanded(
              child: Text(DayNames.dayAndHour(context, subTitle),
                  style: LavkooType.small.copyWith(color: palette.mutedText)),
            ),
          ]),
          const SizedBox(height: 16),
          if (imageUrl?.isNotEmpty ?? false) ...<Widget>[
            LavkooPhotoWidget(
                url: imageUrl!,
                height: 190,
                corners: BorderRadius.circular(20)),
            const SizedBox(height: 16),
          ],
          LavkooNameText(
              _hasWords
                  ? description!
                  : getTranslated('notification_message', context)!,
              style: LavkooType.note
                  .copyWith(fontSize: 15.5, height: 1.7, color: palette.text)),
          if (!_hasWords) ...<Widget>[
            const SizedBox(height: 12),
            Text(getTranslated('notification_note', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.6, color: palette.mutedText)),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
