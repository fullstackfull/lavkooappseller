import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_update_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The shop as its customers meet it: its cover, its face and its name, then what it holds.
class ShopCardWidget extends StatelessWidget {
  const ShopCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<ShopController>(builder: (context, shopInfo, _) {
      final ShopModel? shop = shopInfo.shopModel;
      final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText);

      return Column(children: [
        LavkooCardWidget(
          margin: const EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.zero,
          child: Column(children: [
            Stack(clipBehavior: Clip.none, children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(LavkooShape.card)),
                child: SizedBox(
                  height: 124,
                  width: double.infinity,
                  child: CustomImageWidget(image: '${shop?.bannerFullUrl?.path}'),
                ),
              ),
              PositionedDirectional(
                bottom: -34,
                start: 16,
                child: Container(
                  height: 76,
                  width: 76,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                      color: palette.surface, borderRadius: BorderRadius.circular(LavkooShape.input)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: CustomImageWidget(image: '${shop?.imageFullUrl?.path}'),
                  ),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(104, 6, 8, 0),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const ShopUpdateScreen())),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(getTranslated('edit', context)!),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(shop?.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 20, height: 1.3, color: palette.text)),
                const SizedBox(height: 2),
                Text('${getTranslated('created_at', context)} ${DayNames.day(context, shop?.createdAt)}',
                    style: quiet),
                if (shop?.taxIdentificationNumber != null && shop?.tinExpireDate != null)
                  Text(
                    '${getTranslated('tin', context)} ${shop?.taxIdentificationNumber}'
                    ' · ${getTranslated('exp', context)} ${DayNames.day(context, shop?.tinExpireDate)}',
                    style: quiet,
                  ),
              ]),
            ),
          ]),
        ),
        LavkooCardWidget(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: IntrinsicHeight(
            child: Row(children: [
              ShopInfoCard(title: getTranslated('products', context)!, count: '${shop?.totalProducts ?? 0}'),
              const VerticalDivider(width: 1),
              ShopInfoCard(title: getTranslated('orders', context)!, count: '${shop?.totalOrder ?? 0}'),
              const VerticalDivider(width: 1),
              ShopInfoCard(title: getTranslated('reviews', context)!, count: '${shop?.totalReview ?? 0}'),
            ]),
          ),
        ),
      ]);
    });
  }
}

class ShopInfoCard extends StatelessWidget {
  final String title;
  final String count;
  const ShopInfoCard({super.key, required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Expanded(
      child: Column(children: [
        Text(count, style: robotoBold.copyWith(fontSize: 20, color: palette.text)),
        Text(title, style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
      ]),
    );
  }
}
