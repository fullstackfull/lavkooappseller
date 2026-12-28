import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_edit_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The balance as the card it is paid out to: what can be taken out now, whose it is, and the way to the
/// entries it was made of.
class WithdrawBalanceWidget extends StatelessWidget {
  const WithdrawBalanceWidget({super.key, required this.wallet, this.owner});

  final Wallet? wallet;

  /// The name on the card.
  final String? owner;

  @override
  Widget build(BuildContext context) {
    final Wallet? wallet = this.wallet;
    final (String amount, String? currencies) = wallet == null
        ? ('—', null)
        : balanceApart(PriceConverter.amountOfBalance(
            context, wallet.totalEarning ?? 0, wallet.currencies,
            truncate: true));

    return LavkooStageWidget(
      litBy: amount,
      padding: EdgeInsets.zero,
      buttons: <Widget>[
        LavkooRoundButtonWidget(
          icon: Icons.receipt_long_outlined,
          label: getTranslated('statement', context)!,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (BuildContext context) => const StatementScreen())),
        ),
      ],
      child: CustomPaint(
        painter: _RingsOnTheCard(
            isRtl: Directionality.of(context) == TextDirection.rtl),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooStageNameWidget(getTranslated('balance_withdraw', context)!),
              const SizedBox(height: 14),
              LavkooCountWidget(amount,
                  size: 54, markColor: LavkooPalette.dark.accent),
              if (currencies != null) CurrenciesTogetherWidget(currencies),
              const SizedBox(height: 34),
              Row(spacing: 16, children: <Widget>[
                const _Chip(),
                Expanded(
                  child: Text(owner ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LavkooType.label
                          .copyWith(color: LavkooPalette.dark.secondText)),
                ),
                const LavkooLogoWidget(height: 17, onDark: true),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// The balance and the currencies it holds, apart: the figure stays whole and its currencies are said
/// under it.
(String, String?) balanceApart(String balance) {
  final int at = balance.indexOf(' (');

  return at < 0
      ? (balance, null)
      : (
          balance.substring(0, at),
          balance.substring(at + 2, balance.length - 1)
        );
}

/// Says under a balance that the sales of several currencies stand in it, side by side.
class CurrenciesTogetherWidget extends StatelessWidget {
  const CurrenciesTogetherWidget(this.currencies, {super.key});

  final String currencies;

  @override
  Widget build(BuildContext context) => Text(
        getTranslated('balance_of_several_currencies', context)!
            .replaceAll('{currencies}', '\u2066$currencies\u2069'),
        style: LavkooType.note
            .copyWith(color: LavkooPalette.of(context).secondText),
      );
}

/// Asks how much of the balance is taken out, and where to.
Future<void> askForAWithdrawal(BuildContext context) {
  final double balance = Provider.of<ProfileController>(context, listen: false)
          .userInfoModel
          ?.wallet
          ?.totalEarning ??
      0;

  return showLavkooSheet<void>(
      context, (_) => CustomEditDialogWidget(totalEarning: balance));
}

/// The two rings of the house, drawn large and quiet into the foot of the card.
class _RingsOnTheCard extends CustomPainter {
  const _RingsOnTheCard({required this.isRtl});

  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRRect(RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(LavkooShape.stage)));
    final double wide = size.shortestSide * .52;
    final Offset middle =
        Offset(isRtl ? wide * .38 : size.width - wide * .38, size.height * .74);
    for (final (double shift, Color colour, double weight)
        in <(double, Color, double)>[
      (-.62, LavkooPalette.dark.successLow, 15),
      (.62, LavkooPalette.dark.accent, 15),
    ]) {
      final Rect ring = Rect.fromCircle(
          center: middle + Offset(shift * wide * (isRtl ? -1 : 1), 0),
          radius: wide * .92);
      canvas.drawCircle(
          ring.center,
          ring.width / 2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = weight
            ..shader = SweepGradient(
              transform: const GradientRotation(-math.pi / 3),
              colors: <Color>[
                colour.withValues(alpha: .02),
                colour.withValues(alpha: .36),
                colour.withValues(alpha: .1),
                colour.withValues(alpha: .02),
              ],
            ).createShader(ring));
    }
  }

  @override
  bool shouldRepaint(_RingsOnTheCard old) => old.isRtl != isRtl;
}

/// The chip of a bank card, in the sand of the house.
class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) => const SizedBox(
      width: 40, height: 29, child: CustomPaint(painter: _ChipPainter()));
}

class _ChipPainter extends CustomPainter {
  const _ChipPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final RRect chip =
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(7));
    canvas.drawRRect(
        chip,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF1DDBB),
              LavkooPalette.sand,
              Color(0xFFA8804F)
            ],
          ).createShader(Offset.zero & size));

    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x8C3B2A12);
    final Rect middle = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * .36,
        height: size.height * .5);
    canvas.drawRRect(
        RRect.fromRectAndRadius(middle, const Radius.circular(4)), line);
    for (final double y in <double>[size.height * .34, size.height * .66]) {
      canvas
        ..drawLine(Offset(0, y), Offset(middle.left, y), line)
        ..drawLine(Offset(middle.right, y), Offset(size.width, y), line);
    }
    canvas
      ..drawLine(Offset(middle.center.dx, 0), middle.topCenter, line)
      ..drawLine(middle.bottomCenter, Offset(middle.center.dx, size.height), line);
  }

  @override
  bool shouldRepaint(_ChipPainter old) => false;
}
