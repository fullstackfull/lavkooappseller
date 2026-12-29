import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/category_wise_shipping_model.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/shelf_of_a_department_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/way_of_charging_stage_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One price for the products of a department: its shelves under each other, each with its tag to write on.
class CategoryWiseShippingScreen extends StatefulWidget {
  const CategoryWiseShippingScreen({super.key});

  @override
  State<CategoryWiseShippingScreen> createState() =>
      _CategoryWiseShippingScreenState();
}

class _CategoryWiseShippingScreenState
    extends State<CategoryWiseShippingScreen> {
  List<DeliveryOfADepartment> _shelves = <DeliveryOfADepartment>[];
  bool _wasTried = false;
  String? _refusal;

  Iterable<DeliveryOfADepartment> get _changed =>
      _shelves.where((DeliveryOfADepartment shelf) => shelf.isChanged);

  @override
  void initState() {
    super.initState();
    _fill();
    _load();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  /// What was typed meanwhile is not written over.
  Future<void> _load() async {
    await context.read<ShippingController>().getCategoryWiseShippingMethod();
    if (mounted && _changed.isEmpty) setState(_fill);
  }

  void _fill() {
    _clear();
    _shelves = <DeliveryOfADepartment>[
      for (final AllCategoryShippingCost department
          in context.read<ShippingController>().categoryWiseShipping ??
              <AllCategoryShippingCost>[])
        DeliveryOfADepartment(department,
            asKept: PriceConverter.convertPriceWithoutSymbol(
                context, department.cost)),
    ];
  }

  void _clear() {
    for (final DeliveryOfADepartment shelf in _shelves) {
      shelf.dispose();
    }
  }

  Future<void> _save() async {
    setState(() {
      _wasTried = true;
      _refusal = null;
    });
    for (final DeliveryOfADepartment shelf in _shelves) {
      if (shelf.amount == null) return shelf.node.requestFocus();
    }

    final String? refusal =
        await context.read<ShippingController>().setCategoryWiseShippingCost(
      ids: <int?>[
        for (final DeliveryOfADepartment shelf in _shelves) shelf.department.id
      ],
      costs: <double>[
        for (final DeliveryOfADepartment shelf in _shelves) shelf.amount!
      ],
      isPerPiece: <bool>[
        for (final DeliveryOfADepartment shelf in _shelves) shelf.isPerPiece
      ],
    );
    if (!mounted) return;
    setState(() {
      _refusal = refusal;
      if (refusal == null) {
        _wasTried = false;
        _fill();
      }
    });
    if (refusal == null) {
      showCustomSnackBarWidget(
          getTranslated('category_cost_updated_successfully', context), context,
          isError: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShippingController shipping = context.watch<ShippingController>();
    final String? why = shipping.whyNotRead(ShippingController.departments);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(children: <Widget>[
            const WayOfChargingStageWidget(way: WayOfCharging.category),
            if (_shelves.isNotEmpty)
              for (final DeliveryOfADepartment shelf in _shelves)
                ShelfOfADepartmentWidget(
                  key: ObjectKey(shelf),
                  delivery: shelf,
                  onChanged: () => setState(() {}),
                  fault: _wasTried && shelf.amount == null
                      ? getTranslated('write_a_price_or_nought', context)
                      : null,
                )
            else if (why != null)
              LavkooUnreadWidget(why: why, again: _load)
            else if (shipping.categoryWiseShipping == null)
              const LavkooBonesWidget(height: 148, count: 3)
            else
              LavkooEmptyWidget(
                scene: LavkooScene.shelf,
                sceneSize: 120,
                title: getTranslated('no_category_to_ship_yet', context)!,
                note: getTranslated('no_category_to_ship_yet_note', context),
              ),
          ]),
        ),
      ),
      bottomNavigationBar:
          _shelves.isEmpty ? null : _saveBar(isBusy: shipping.isLoading),
    );
  }

  Widget _saveBar({required bool isBusy}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int changed = _changed.length;

    return LavkooBottomBarWidget(
      above: _refusal == null && changed == 0
          ? null
          : Text(
              _refusal ??
                  '${getTranslated('changed_departments', context)} $changed',
              style: LavkooType.note.copyWith(
                  color:
                      _refusal == null ? palette.secondText : palette.error)),
      children: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated('save_update', context)!,
          isBusy: isBusy,
          onPressed: changed == 0 ? null : _save,
        ),
      ],
    );
  }
}
