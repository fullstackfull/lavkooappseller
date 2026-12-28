import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/sales_sheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The name of the first page, the day it is about, and the currency its figures are read in where the
/// shop sells in more than one.
class HomeTitleWidget extends StatelessWidget {
  const HomeTitleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ShopFiguresController figures =
        context.watch<ShopFiguresController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 16, 14),
      child: Row(children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(getTranslated('today', context)!,
                    style: LavkooType.pageTitle
                        .copyWith(height: 1.2, color: palette.text)),
              ),
              Text(
                  _dayOfTheServer(figures.lately) ??
                      DayNames.named(context, DateTime.now()),
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ],
          ),
        ),
        if (figures.currencies.length > 1)
          CurrencyOfTheFiguresWidget(controller: figures),
      ]),
    );
  }

  /// The last day that has a figure is the one the server calls today.
  static String? _dayOfTheServer(ShopFigures? lately) {
    final List<double?>? days = lately?.orders.series;
    if (days == null) return null;
    final int today = days.lastIndexWhere((double? orders) => orders != null);

    return lately!.period.longLabels.elementAtOrNull(today);
  }
}
