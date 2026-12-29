import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/way_of_charging_stage_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Every product carries its own price of delivery: where that is written, as the way one walks to it.
class ProductWiseShippingWidget extends StatelessWidget {
  const ProductWiseShippingWidget({super.key});

  static const List<String> _steps = <String>[
    'open_the_product_you_want',
    'write_what_its_delivery_costs',
    'say_whether_every_piece_counts',
  ];

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: <Widget>[
          const WayOfChargingStageWidget(way: WayOfCharging.product),
          for (final (int at, String step) in _steps.indexed)
            LavkooWaysideWidget(
              on: at == _steps.length - 1
                  ? LavkooRoadOn.ends
                  : LavkooRoadOn.travelled,
              mark: Text('${at + 1}',
                  style: LavkooType.figure(24,
                      weight: 300, color: palette.warning)),
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 22),
                child: Text(getTranslated(step, context)!,
                    style: LavkooType.words(15, FontWeight.w500, palette.text)
                        .copyWith(height: 1.55)),
              ),
            ).animateListEntrance(at),
          Text(getTranslated('product_wise_delivery_note', context)!,
              style: LavkooType.note
                  .copyWith(height: 1.55, color: palette.secondText)),
        ],
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        FilledButton(
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => const ProductListMenuScreen())),
          child: Text(getTranslated('to_the_products', context)!),
        ),
      ]),
    );
  }
}
