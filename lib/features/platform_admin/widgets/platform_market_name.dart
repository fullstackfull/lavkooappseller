import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/market_flag_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A market with its flag, named as the platform names it.
class PlatformMarketNameWidget extends StatelessWidget {
  const PlatformMarketNameWidget(this.code, {super.key, this.style});

  final String code;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 7,
        children: <Widget>[
          MarketFlagWidget(code: code, width: 20),
          Flexible(
            child: Text(PlatformAdminTexts.marketName(context, code),
                style: style ??
                    LavkooType.small.copyWith(
                        height: 1.4,
                        color: LavkooPalette.of(context).secondText)),
          ),
        ],
      );
}
