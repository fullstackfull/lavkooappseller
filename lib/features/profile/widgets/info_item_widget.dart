import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';

/// What the shop holds and what it brought in so far.
class InfoItemWidget extends StatelessWidget {
  const InfoItemWidget({super.key, required this.seller});

  final ProfileInfoModel seller;

  @override
  Widget build(BuildContext context) {
    final String symbol = Provider.of<SplashController>(context, listen: false).myCurrency?.symbol ?? '';

    return LavkooCardWidget(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(children: <Widget>[
          _figure(context, 'products', '${seller.productCount ?? 0}'),
          const VerticalDivider(width: 1, indent: 14, endIndent: 14),
          _figure(context, 'orders', '${seller.ordersCount ?? 0}'),
          const VerticalDivider(width: 1, indent: 14, endIndent: 14),
          _figure(context, 'earned',
              '$symbol ${NumberFormat.compact().format(double.tryParse('${seller.wallet?.totalEarning}') ?? 0)}'),
        ]),
      ),
    );
  }

  Widget _figure(BuildContext context, String name, String value) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, maxLines: 1, style: robotoBold.copyWith(fontSize: 18, height: 1.3, color: palette.text)),
          ),
          const SizedBox(height: 2),
          Text(getTranslated(name, context)!,
              textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
        ]),
      ),
    );
  }
}
