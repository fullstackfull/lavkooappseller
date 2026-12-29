import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/put_on_the_bill.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How many of a product are on the bill, in a capsule that opens out of the plus with the first of them. It is a
/// piece of the night on any photograph.
class BillCapsuleWidget extends StatelessWidget {
  const BillCapsuleWidget({super.key, required this.product});

  final Product product;

  static const double _touch = 44;

  @override
  Widget build(BuildContext context) {
    final int count = context.select<CartController, int>(
        (CartController till) => till.countOf(product));
    final bool isOnTheBill = count > 0;

    final Widget parts = Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      if (isOnTheBill && !product.hasKinds)
        _button(
            context,
            Icons.remove_rounded,
            20,
            'decrease',
            () => Provider.of<CartController>(context, listen: false)
                .takeOneOff(context, product)),
      if (isOnTheBill)
        Padding(
          padding: EdgeInsetsDirectional.only(start: product.hasKinds ? 16 : 0),
          child: Semantics(
            liveRegion: true,
            label: '${getTranslated('quantity', context)}: $count',
            excludeSemantics: true,
            child: LavkooFigureText('$count',
                size: 18, weight: 600, color: LavkooPalette.dark.text),
          ),
        ),
      _button(context, Icons.add_circle, 28, 'add',
          () => putOnTheBill(context, product)),
    ]);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: LavkooLight.onSandLamp.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(LavkooShape.button),
      ),
      child: LavkooGrowWidget(
          alignment: AlignmentDirectional.centerEnd, child: parts),
    );
  }

  Widget _button(BuildContext context, IconData icon, double size, String does,
          VoidCallback onTap) =>
      IconButton(
        tooltip: getTranslated(does, context),
        padding: EdgeInsets.zero,
        constraints:
            const BoxConstraints.tightFor(width: _touch, height: _touch),
        style:
            const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
        onPressed: () {
          LavkooHaptics.selection();
          onTap();
        },
        icon: Icon(icon,
            size: size,
            color: product.isSoldOut
                ? LavkooPalette.dark.mutedText
                : LavkooPalette.dark.accentBright),
      );
}
