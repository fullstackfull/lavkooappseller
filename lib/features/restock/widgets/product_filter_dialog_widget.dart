import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_loader_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';


class ProductFilterDialog extends StatefulWidget {
  final int? sellerId;
  final bool fromShop;
  const ProductFilterDialog({super.key, this.sellerId,  this.fromShop = true});

  @override
  ProductFilterDialogState createState() => ProductFilterDialogState();
}

class ProductFilterDialogState extends State<ProductFilterDialog> {
  List<int> authors = [];
  List<int> publishingHouses = [];


  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RestockController>(builder: (context, restockProvider, child) {
      final bool hasChoice = restockProvider.startDate != null || restockProvider.selectedBrandIds.isNotEmpty;

      return LavkooSheetWidget(
        title: getTranslated('filter_data', context)!,
        actions: [
          CustomButtonWidget(
            btnTxt: getTranslated('clear_filter', context),
            backgroundColor: LavkooPalette.of(context).mutedText,
            onTap: () async {
              showDialog(context: context, builder: (ctx) => const CustomLoaderWidget());
              await restockProvider.resetChecked();
              if (context.mounted) {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              }
            },
          ),
          CustomButtonWidget(
            btnTxt: getTranslated('apply', context),
            backgroundColor: hasChoice ? null : LavkooPalette.of(context).mutedText,
            onTap: () {
              if (!hasChoice) return;
              restockProvider.getRestockProductList(1);
              Navigator.pop(context);
            },
          ),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooFilterPartWidget(title: getTranslated('restoke_request_date', context)!, children: [
            ActionChip(
              avatar: Icon(Icons.calendar_today_outlined, size: 17, color: LavkooPalette.of(context).primary),
              label: Text('${_day(restockProvider.startDate, 'start_date')} – ${_day(restockProvider.endDate, 'end_date')}'),
              onPressed: () => _chooseTheDays(restockProvider),
            ),
          ]),
          if (restockProvider.brands?.isNotEmpty ?? false)
            LavkooFilterPartWidget(title: getTranslated('brand', context)!, children: [
              for (int index = 0; index < restockProvider.brands!.length; index++)
                FilterChip(
                  label: Text('${restockProvider.brands![index].name} (${restockProvider.brands![index].productCount})'),
                  selected: restockProvider.brands![index].checked!,
                  onSelected: (_) => restockProvider.checkedToggleBrand(index),
                ),
            ]),
        ]),
      );
    });
  }

  Future<void> _chooseTheDays(RestockController restock) async {
    final DateFormat written = DateFormat('yyyy-MM-dd');
    final DateTimeRange? days = await pickLavkooDays(
      context,
      title: getTranslated('restoke_request_date', context),
      first: DateTime(2020),
      last: DateTime.now(),
      from: DateTime.tryParse(restock.startDate ?? ''),
      to: DateTime.tryParse(restock.endDate ?? ''),
    );
    if (days == null || !mounted) return;
    restock.selectDate(context, written.format(days.start), written.format(days.end));
  }

  String _day(String? date, String name) => date != null
      ? DateConverter.localDateToIsoStringDate(DateTime.parse(date))
      : getTranslated(name, context)!;
}
