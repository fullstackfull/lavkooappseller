import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/add_new_customer_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/customer_book_widget.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// The book of the customers: for the bill of the counter, for the filter of the orders, or for a coupon. A touch
/// chooses and goes back.
class CustomerSearchScreen extends StatefulWidget {
  const CustomerSearchScreen(
      {super.key, this.isCoupon = false, this.fromOrderFilter = false});

  final bool isCoupon;
  final bool fromOrderFilter;

  @override
  State<CustomerSearchScreen> createState() => _CustomerSearchScreenState();
}

class _CustomerSearchScreenState extends State<CustomerSearchScreen> {
  /// So many the server names until somebody is looked for.
  static const int _namedAtFirst = 10;

  final TextEditingController searchController = TextEditingController();
  final DebounceHelper _pause = DebounceHelper(milliseconds: 300);

  bool get _isForTheTill => !widget.isCoupon && !widget.fromOrderFilter;
  int? get _onTheBill => context.read<CustomerController>().customerId;

  @override
  void initState() {
    super.initState();
    if (!widget.isCoupon) {
      context.read<CustomerController>().getCustomerList('all');
    } else if (context.read<CouponController>().couponCustomerList == null) {
      context.read<CouponController>().getCouponCustomerList(context, '');
    }
  }

  @override
  void dispose() {
    _pause.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _lookFor(String wanted) => _pause.run(() {
        if (!mounted) return;
        widget.isCoupon
            ? context
                .read<CouponController>()
                .getCouponCustomerList(context, wanted)
            : context.read<CustomerController>().searchCustomer(context, wanted);
      });

  static String nameOf(Customers customer) =>
      '${customer.fName ?? ''} ${customer.lName ?? ''}'.trim();

  void _choose(Customers customer) {
    if (widget.isCoupon) {
      final CouponController coupons = context.read<CouponController>();
      coupons
        ..setCustomerInfo(customer.id, nameOf(customer), true)
        ..searchCustomerController.text = nameOf(customer)
        ..setCouponCustomerIndex(coupons.couponCustomerList!.indexOf(customer),
            customer.id ?? 0, true);
    } else if (widget.fromOrderFilter) {
      context
          .read<OrderController>()
          .askForOrdersOf(customer.id!, nameOf(customer));
    } else if (PosCustomerId.isRegistered(customer.id)) {
      context.read<CustomerController>().setCustomerInfo(customer.id,
          nameOf(customer), customer.phone, true, customer.walletBalance);
      context.read<CartController>().searchCustomerController.text =
          nameOf(customer);
    } else {
      context.read<CustomerController>().serveAWalkIn();
    }
    Navigator.pop(context);
  }

  /// Who stands before the names of the book: everybody, or nobody in particular.
  Widget? _firstOfAll(List<Customers> found) {
    if (widget.fromOrderFilter) {
      final String everybody = getTranslated('all_customer', context)!;

      return CustomerLineWidget(
          name: everybody,
          icon: Icons.groups_outlined,
          onTap: () => _choose(Customers(id: -1, fName: everybody)));
    }
    if (_isForTheTill) {
      return CustomerLineWidget(
          name: getTranslated('walk_in_customer', context)!,
          note: getTranslated('without_an_account', context),
          icon: Icons.person_outline_rounded,
          isChosen: PosCustomerId.isWalkIn(_onTheBill),
          onTap: () => _choose(Customers(id: 0)));
    }
    final Customers? everybody =
        found.where((Customers customer) => customer.id == 0).firstOrNull;

    return everybody == null
        ? null
        : CustomerLineWidget(
            name: getTranslated('all_customer', context)!,
            icon: Icons.groups_outlined,
            onTap: () => _choose(everybody));
  }

  Widget _lineOf(Customers customer) {
    final double balance = customer.walletBalance ?? 0;

    return CustomerLineWidget(
      name: nameOf(customer),
      phone: customer.phone,
      isChosen: _isForTheTill && customer.id == _onTheBill,
      wallet: _isForTheTill && balance > 0
          ? PriceConverter.convertPrice(context, balance)
          : null,
      onTap: () => _choose(customer),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CustomerController customers = context.watch<CustomerController>();
    final List<Customers>? found = widget.isCoupon
        ? context.watch<CouponController>().couponCustomerList
        : customers.searchedCustomerList;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated(
              _isForTheTill ? 'choose_a_customer' : 'customers', context)),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: CustomSearchFieldWidget(
            controller: searchController,
            hint: getTranslated('name_or_whole_number', context),
            prefix: Images.iconsSearch,
            iconPressed: () => FocusScope.of(context).unfocus(),
            onSubmit: _lookFor,
            onChanged: _lookFor,
          ),
        ),
        Expanded(
          child: found == null
              ? LavkooUnreadWidget(
                  why: widget.isCoupon ? null : customers.whyNotRead(),
                  again: () => customers.getCustomerList('all'),
                  waiting: const LavkooBonesWidget(
                      of: LavkooBones.row, height: 68, count: 7))
              : AnimatedOpacity(
                  duration: LavkooMotion.lightIn,
                  opacity: !widget.isCoupon && customers.isLooking ? .5 : 1,
                  child: _book(found)),
        ),
      ]),
    );
  }

  Widget _book(List<Customers> found) {
    final List<Customers> named =
        found.where((Customers customer) => customer.id != 0).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: <Widget>[
        if (_firstOfAll(found) case final Widget first) first,
        CustomerBookWidget<Customers>(
            customers: named, nameOf: nameOf, lineOf: _lineOf),
        if (named.isEmpty && searchController.text.isNotEmpty)
          LavkooEmptyWidget(
            scene: LavkooScene.searchNone,
            title: getTranslated('no_customer_of_this_name', context)!,
            note: getTranslated('write_the_whole_number_or_name', context),
          )
        else if (!widget.isCoupon &&
            searchController.text.isEmpty &&
            named.length >= _namedAtFirst)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(getTranslated('these_are_the_first_customers', context)!,
                style: LavkooType.note.copyWith(
                    height: 1.5,
                    color: LavkooPalette.of(context).secondText)),
          ),
        if (_isForTheTill)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.person_add_alt_rounded, size: 20),
              label: Text(getTranslated('add_new_customer', context)!),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const AddNewCustomerScreen())),
            ),
          ),
      ],
    );
  }
}
