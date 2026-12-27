import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_edit_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/wallet/controllers/wallet_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What can be taken out now, and the way to take it out.
class WithdrawBalanceWidget extends StatefulWidget {
  const WithdrawBalanceWidget({super.key});

  @override
  State<WithdrawBalanceWidget> createState() => _WithdrawBalanceWidgetState();
}

class _WithdrawBalanceWidgetState extends State<WithdrawBalanceWidget> {
  @override
  void initState() {
    Provider.of<WalletController>(context, listen: false)
        .getWithdrawMethods(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final Color sheetColor = LavkooPalette.of(context).surface;

    return LavkooNightPanelWidget(
      child: Consumer<ProfileController>(
        builder: (BuildContext context, ProfileController seller, _) {
          final Wallet? wallet = seller.userInfoModel?.wallet;
          final double balance = wallet?.totalEarning ?? 0;

          return Column(children: <Widget>[
            LavkooMainFigureWidget(
              name: getTranslated('balance_withdraw', context)!,
              value: wallet == null
                  ? '—'
                  : PriceConverter.amountOfBalance(context, balance, wallet.currencies, truncate: true),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => showModalBottomSheet<void>(
                  backgroundColor: sheetColor,
                  isScrollControlled: true,
                  context: context,
                  builder: (_) => CustomEditDialogWidget(totalEarning: balance),
                ),
                icon: const Icon(Icons.north_east_rounded, size: 19),
                label: Text(getTranslated('withdraw', context)!),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
