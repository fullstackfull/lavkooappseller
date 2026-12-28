import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/models/restock_brand_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Of which days and of which brands the requests are to be. What is chosen is kept in the sheet until it is asked for.
class ProductFilterDialog extends StatefulWidget {
  const ProductFilterDialog({super.key});

  @override
  ProductFilterDialogState createState() => ProductFilterDialogState();
}

class ProductFilterDialogState extends State<ProductFilterDialog> {
  late final RestockController _restock = context.read<RestockController>();
  late DateTime? _from = DateTime.tryParse(_restock.startDate ?? '');
  late DateTime? _to = DateTime.tryParse(_restock.endDate ?? '');
  late final Set<int> _brands = <int>{
    for (final (int index, Brands brand) in _all.indexed)
      if (brand.checked ?? false) index,
  };
  bool _isOpen = false;

  List<Brands> get _all => _restock.brands ?? const <Brands>[];

  Future<void> _chooseTheDays() async {
    final DateTimeRange? days = await pickLavkooDays(
      context,
      title: getTranslated('restoke_request_date', context),
      first: DateTime(2020),
      last: DateTime.now(),
      from: _from,
      to: _to,
    );
    if (days == null || !mounted) return;
    setState(() {
      _from = days.start;
      _to = days.end;
    });
  }

  void _show() {
    final DateFormat written = DateFormat('yyyy-MM-dd', 'en');
    _restock.selectDate(_from == null ? null : written.format(_from!),
        _to == null ? null : written.format(_to!));
    for (final (int index, Brands brand) in _all.indexed) {
      if ((brand.checked ?? false) != _brands.contains(index)) {
        _restock.checkedToggleBrand(index);
      }
    }
    _restock.getRestockProductList(1);
    Navigator.pop(context);
  }

  void _clear() {
    if (_restock.filterCount > 0) _restock.resetChecked();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('filter_data', context)!,
        actions: <Widget>[
          OutlinedButton(
              onPressed: _clear,
              child: Text(getTranslated('clear_filter', context)!)),
          FilledButton(
              onPressed: _show, child: Text(getTranslated('apply', context)!)),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooTapFieldWidget(
              label: getTranslated('restoke_request_date', context)!,
              icon: Icons.calendar_today_rounded,
              placeholder: getTranslated('all_days', context),
              value: _from == null || _to == null
                  ? null
                  : DayNames.range(context, _from!, _to!),
              onTap: _chooseTheDays,
            ),
            if (_all.isNotEmpty)
              LavkooFilterPartWidget(
                title: getTranslated('brand', context)!,
                isOpen: _isOpen,
                onMore: () => setState(() => _isOpen = !_isOpen),
                children: <Widget>[
                  for (final (int index, Brands brand) in _all.indexed)
                    FilterChip(
                      label: Text('${brand.name} (${brand.productCount ?? 0})'),
                      selected: _brands.contains(index),
                      onSelected: (bool isChosen) {
                        LavkooHaptics.selection();
                        setState(() => isChosen
                            ? _brands.add(index)
                            : _brands.remove(index));
                      },
                    ),
                ],
              ),
          ],
        ),
      );
}
