import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/models/inventory_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where the goods are kept, each place behind a gate of its own; light burns in the one that is used first.
class WarehousesWidget extends StatelessWidget {
  const WarehousesWidget({super.key, required this.warehouses});

  final List<WarehouseModel> warehouses;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooSectionTitleWidget(
              title: getTranslated('warehouses', context)!,
              padding: const EdgeInsets.only(top: 24, bottom: 10),
            ),
            for (final WarehouseModel warehouse in warehouses)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _place(context, warehouse),
              ),
          ],
        ),
      );

  Widget _place(BuildContext context, WarehouseModel warehouse) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: <Widget>[
      LavkooNicheWidget(
        width: 64,
        height: 66,
        foot: 10,
        glow: warehouse.isDefault ? palette.accent : null,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Icon(Icons.warehouse_outlined,
              size: 28,
              color: warehouse.isDefault ? palette.accent : palette.secondText),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooNameText(warehouse.name ?? '#${warehouse.id}',
                style: LavkooType.title.copyWith(color: palette.text)),
            if (warehouse.address?.isNotEmpty ?? false)
              LavkooNameText(warehouse.address!,
                  style: LavkooType.note
                      .copyWith(height: 1.5, color: palette.mutedText)),
          ],
        ),
      ),
      if (warehouse.isDefault) ...<Widget>[
        const SizedBox(width: 10),
        LavkooPillWidget(
            text: getTranslated('default', context)!, color: palette.accent),
      ],
    ]);
  }
}
