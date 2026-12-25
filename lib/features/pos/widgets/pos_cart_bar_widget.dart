import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/controller/tutorial_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The way from the shelf to the bill, with what is in the cart so far. It stands between the button of
/// the scanner and the one of the setup steps, and only while there is something to pay for.
class PosCartBarWidget extends StatelessWidget {
  const PosCartBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final CartController cartController = context.watch<CartController>();
    final int lines = cartController.currentCartModel?.cart?.length ?? 0;
    if (lines == 0) return const SizedBox();

    return PositionedDirectional(
      start: context.watch<TutorialController>().isVisible ? 80 : 16,
      end: 88,
      bottom: Dimensions.floatingNavClearance,
      child: Material(
        color: palette.primary,
        shape: const StadiumBorder(),
        elevation: 6,
        shadowColor: palette.primary.withValues(alpha: .4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const PosScreen())),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(children: <Widget>[
              Expanded(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                          '${getTranslated('billing_section', context)} ($lines)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: robotoMedium.copyWith(
                              fontSize: 12.5, color: palette.onPrimary)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                            PriceConverter.convertPrice(
                                context, cartController.amount),
                            semanticsLabel:
                                '${getTranslated('subtotal', context)}: ${PriceConverter.convertPrice(context, cartController.amount)}',
                            style: robotoBold.copyWith(
                                fontSize: 17, color: palette.onPrimary)),
                      ),
                    ]),
              ),
              Icon(Icons.arrow_forward_rounded, color: palette.onPrimary),
            ]),
          ),
        ),
      ),
    );
  }
}
