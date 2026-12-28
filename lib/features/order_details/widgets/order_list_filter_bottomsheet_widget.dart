import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tick_tiles_widget.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

enum FilterDateType {
  allTime('all_time'),
  today('today'),
  thisWeek('this_week'),
  thisMonth('this_month'),
  customDate('custom_date');

  final String key;
  const FilterDateType(this.key);
}

/// What the list of orders is narrowed to: when, where it was sold, where it stands, how it was paid, whose it is.
class OrderListFilterBottomSheet extends StatefulWidget {
  const OrderListFilterBottomSheet({super.key});

  @override
  State<OrderListFilterBottomSheet> createState() =>
      _OrderListFilterBottomSheetState();
}

class _OrderListFilterBottomSheetState
    extends State<OrderListFilterBottomSheet> {
  /// What is wrong with the days, under the days.
  String? _wrongDays;

  String? _whatIsWrong(OrderController orders) {
    if (orders.filterModel.filterDateType != FilterDateType.customDate.key) {
      return null;
    }
    final DateTime? from = orders.startDateFilter;
    final DateTime? to = orders.endDateFilter;
    if (from == null || to == null) {
      return getTranslated('please_select_start_and_end_date', context);
    }
    return to.isBefore(from)
        ? getTranslated('end_date_should_not_before_start_date', context)
        : null;
  }

  void _show(OrderController orders) {
    final String? wrong = _whatIsWrong(orders);
    if (wrong != null) {
      LavkooHaptics.warning();
      setState(() => _wrongDays = wrong);
      return;
    }
    orders.getOrderList(context, 1, orders.orderType, orders.filterModel);
    Navigator.pop(context);
  }

  void _clear(OrderController orders) {
    orders
      ..resetFilters(refreshOrderList: false)
      ..getOrderList(context, 1, orders.orderType, orders.filterModel);
    setState(() => _wrongDays = null);
  }

  @override
  Widget build(BuildContext context) {
    final OrderController orderController = context.watch<OrderController>();
    final OrderListFilterModel filter = orderController.filterModel;
    final bool isOwnSpan =
        filter.filterDateType == FilterDateType.customDate.key;

    return LavkooSheetWidget(
      title: getTranslated('filter_data', context)!,
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => _clear(orderController),
            child: Text(getTranslated('clear_filter', context)!)),
        FilledButton(
            onPressed: () => _show(orderController),
            child: Text(getTranslated('filter', context)!)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Part(
            title: getTranslated('date_type', context)!,
            isFirst: true,
            child: LavkooChoicesWidget<FilterDateType>(
              padding: EdgeInsets.zero,
              clipBehavior: Clip.none,
              choices: <FilterDateType, String>{
                for (final FilterDateType type in FilterDateType.values)
                  type: getTranslated(type.key, context)!,
              },
              chosen: FilterDateType.values.firstWhere(
                  (FilterDateType type) => type.key == filter.filterDateType,
                  orElse: () => FilterDateType.allTime),
              onChosen: (FilterDateType type) => setState(() {
                filter.filterDateType = type.key;
                _wrongDays = null;
              }),
            ),
          ),
          LavkooGrowWidget(
child: isOwnSpan
                ? _Days(orders: orderController, wrong: _wrongDays)
                : const SizedBox(width: double.infinity),
          ),
          _Part(
            title: getTranslated('show_order_for', context)!,
            child: LavkooTickTilesWidget(ticks: <LavkooTick>[
              _tick('only_pos_orders', Icons.point_of_sale_outlined,
                  filter.onlyPosOrder, (int on) => filter.onlyPosOrder = on),
              _tick(
                  'only_website_orders',
                  Icons.public_rounded,
                  filter.onlyWebsiteOrders,
                  (int on) => filter.onlyWebsiteOrders = on),
            ]),
          ),
          if (orderController.orderType == 'all')
            _Part(
              title: getTranslated('order_status', context)!,
              child: LavkooTickTilesWidget(ticks: <LavkooTick>[
                _stands('pending', getTranslated('pending', context)!, filter),
                _stands(
                    'confirmed', getTranslated('confirmed', context)!, filter),
                _stands('processing', getTranslated('packaging', context)!,
                    filter),
                _stands('out_for_delivery',
                    getTranslated('out_for_delivery', context)!, filter),
                _stands(
                    'delivered', getTranslated('delivered', context)!, filter),
                _stands(
                    'returned', getTranslated('returned', context)!, filter),
                _stands('failed', getTranslated('failed', context)!, filter),
                _stands(
                    'canceled', getTranslated('canceled', context)!, filter),
              ]),
            ),
          _Part(
            title: getTranslated('payment_status', context)!,
            child: LavkooTickTilesWidget(ticks: <LavkooTick>[
              _tick(
                  'paid',
                  Icons.check_circle_outline_rounded,
                  filter.paymentStatusPaid,
                  (int on) => filter.paymentStatusPaid = on),
              _tick(
                  'unpaid',
                  Icons.payments_outlined,
                  filter.paymentStatusUnpaid,
                  (int on) => filter.paymentStatusUnpaid = on),
            ]),
          ),
          _Part(
            title: getTranslated('edit_order_amount_settlement', context)!,
            child: LavkooTickTilesWidget(ticks: <LavkooTick>[
              _tick('has_due_amount', Icons.south_west_rounded,
                  filter.hasDueAmount, (int on) => filter.hasDueAmount = on),
              _tick(
                  'has_return_amount',
                  Icons.north_east_rounded,
                  filter.hasReturnAmount,
                  (int on) => filter.hasReturnAmount = on),
            ]),
          ),
          _Part(
            title: getTranslated('customer', context)!,
            child: _Customer(name: orderController.customerOfTheFilter),
          ),
        ],
      ),
    );
  }

  /// A yes-or-no part of the filter: the server reads 1 and 0.
  LavkooTick _tick(
          String name, IconData icon, int? value, ValueChanged<int> onChanged) =>
      LavkooTick(
        name: getTranslated(name, context)!,
        icon: icon,
        isOn: value == 1,
        onChanged: (bool isOn) => setState(() => onChanged(isOn ? 1 : 0)),
      );

  LavkooTick _stands(
          String status, String name, OrderListFilterModel filter) =>
      LavkooTick(
        name: name,
        mark: LavkooStateMark(LavkooState.ofOrder(status), size: 20),
        isOn: filter.orderStatus.contains(status),
        onChanged: (bool isOn) => setState(() => isOn
            ? filter.orderStatus.add(status)
            : filter.orderStatus.remove(status)),
      );
}

class _Part extends StatelessWidget {
  const _Part({required this.title, required this.child, this.isFirst = false});

  final String title;
  final Widget child;
  final bool isFirst;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: isFirst ? 0 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(title,
                  style: LavkooType.label.copyWith(
                      fontWeight: FontWeight.w800,
                      color: LavkooPalette.of(context).text)),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      );
}

class _Days extends StatelessWidget {
  const _Days({required this.orders, required this.wrong});

  final OrderController orders;
  final String? wrong;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String? written(DateTime? day) =>
        day == null ? null : DayNames.day(context, day);

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(spacing: 10, children: <Widget>[
            Expanded(
              child: LavkooTapFieldWidget(
                label: getTranslated('from', context)!,
                value: written(orders.startDateFilter),
                placeholder: getTranslated('select_date', context),
                icon: Icons.calendar_today_rounded,
                onTap: () => orders.selectFilterDate('start', context),
              ),
            ),
            Expanded(
              child: LavkooTapFieldWidget(
                label: getTranslated('to', context)!,
                value: written(orders.endDateFilter),
                placeholder: getTranslated('select_date', context),
                icon: Icons.calendar_today_rounded,
                onTap: () => orders.selectFilterDate('end', context),
              ),
            ),
          ]),
          if (wrong != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(wrong!,
                    style: LavkooType.small.copyWith(color: palette.error)),
              ),
            ),
        ],
      ),
    );
  }
}

class _Customer extends StatelessWidget {
  const _Customer({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isChosen = name?.isNotEmpty ?? false;

    return LavkooPaneWidget(
      corner: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      edge: isChosen ? palette.accent : null,
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => const CustomerSearchScreen(fromOrderFilter: true))),
      child: Row(children: <Widget>[
        if (isChosen)
          LavkooFaceWidget(name: name!, size: 38)
        else
          SizedBox.square(
              dimension: 38,
              child: Icon(Icons.person_search_outlined,
                  size: 22, color: palette.secondText)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
              isChosen ? name! : getTranslated('select_customer', context)!,
              style: LavkooType.label.copyWith(
                  color: isChosen ? palette.text : palette.secondText)),
        ),
        Icon(Icons.keyboard_arrow_down_rounded, color: palette.mutedText),
      ]),
    );
  }
}
