import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_shares_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Where the money is that does not stand in the balance: what was paid out and what is on its way, what
/// the platform, the delivery and the tax took, and what was taken in cash. Each is measured against the
/// largest of them; they are kinds of money and never one sum. What left the balance comes from the server as a debit: the
/// words say that it went, so it is written without a minus.
class RestOfTheMoneyWidget extends StatelessWidget {
  const RestOfTheMoneyWidget({super.key, required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final Map<String, double> kinds = <String, double>{
      'withdrawn': wallet.withdrawn?.abs() ?? 0,
      'pending_withdrawn': wallet.pendingWithdraw?.abs() ?? 0,
      'commission_given': wallet.commissionGiven ?? 0,
      'delivery_charge_earned': wallet.deliveryChargeEarned ?? 0,
      'total_collected_tax': wallet.totalTaxCollected ?? 0,
      'collected_cash': wallet.collectedCash ?? 0,
    };
    final double largest = kinds.values.fold(0, math.max);

    return LavkooCardWidget(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 15),
      child: LavkooSharesWidget(shares: <LavkooShare>[
        for (final MapEntry<String, double> kind in kinds.entries)
          LavkooShare(
            name: getTranslated(kind.key, context)!,
            part: largest <= 0 ? 0 : kind.value / largest,
            figure: balanceApart(PriceConverter.amountOfBalance(
                    context, kind.value, wallet.currencies))
                .$1,
          ),
      ]),
    );
  }
}
