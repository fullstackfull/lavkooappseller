import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop brought in so far, and under it what it holds and how much was asked of it.
class InfoItemWidget extends StatelessWidget {
  const InfoItemWidget({super.key, required this.seller});

  final ProfileInfoModel seller;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (String earned, String? together) = seller.wallet == null
        ? ('—', null)
        : balanceApart(PriceConverter.amountOfBalance(context,
            seller.wallet!.totalEarning ?? 0, seller.wallet!.currencies));

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Divider(height: 1, color: palette.border),
          const SizedBox(height: 16),
          _figure(context, 'earned', earned, size: 32),
          if (together != null) CurrenciesTogetherWidget(together),
          const SizedBox(height: 14),
          Row(children: <Widget>[
            Expanded(
                child: _figure(
                    context, 'products', '${seller.productCount ?? 0}')),
            Expanded(
                child:
                    _figure(context, 'orders', '${seller.ordersCount ?? 0}')),
          ]),
        ]);
  }

  Widget _figure(BuildContext context, String name, String value,
      {double size = 24}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated(name, context)!,
              style: LavkooType.note
                  .copyWith(fontSize: 13, color: palette.mutedText)),
          LavkooFigureText(value, size: size, color: palette.text),
        ]);
  }
}
