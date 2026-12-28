import 'dart:io';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/barcode/screens/bar_code_generator_screen.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/order_step_enum.dart';
import 'package:syriacosmeticsmanger/features/order/screens/edit_address_screen.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/order/screens/select_location_screen.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/location_search_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/reach_customer_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_list_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_setup_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/screens/edit_product_screen.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/edit%20_product_bottomsheet.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/edit_product_search_suggestion.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/receipt_printer.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_print_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_choice.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/delete_product_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/limited_stock_product_update_dialog.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart'
    hide Order, Product;
import 'package:syriacosmeticsmanger/features/refund/enums/refund_period_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_details_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/change_log_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_decision_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_period_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/return_details_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_deed_sheets.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';

/// The pages a shop works on all day, for `tool/draw_the_app_test.dart`: orders, goods, stock and the till.
///
/// `ORDER=124029` names the order, the request for money or the return of the shop that is opened, `PRODUCT=934` its
/// product.
final int _order = int.parse(Platform.environment['ORDER'] ?? '1105');

/// A refund and a return of the shop that is drawn.
final int _refund = int.parse(Platform.environment['REFUND'] ?? '$_order');
final int _return = int.parse(Platform.environment['RETURN'] ?? '$_order');
final int _product = int.parse(Platform.environment['PRODUCT'] ?? '934');

final Map<String, Widget Function()> pagesOfTheCounter =
    <String, Widget Function()>{
  'orders-pending': () => const _OrdersAt(tab: 1),
  'orders-on-the-road': () => const _OrdersAt(tab: 8),
  'orders-delivered': () => const _OrdersAt(tab: 3),
  'orders-failed': () => const _OrdersAt(tab: 5),
  'orders-filtered': () => _OrdersAt(
      tab: 0, narrow: (OrderListFilterModel filter) => filter.onlyPosOrder = 1),
  'orders-filter-days': () => _OrdersAt(
      tab: 0,
      isFilterOpen: true,
      narrow: (OrderListFilterModel filter) => filter
        ..filterDateType = 'custom_date'
        ..onlyWebsiteOrders = 1
        ..orderStatus.addAll(<String>['pending', 'delivered'])
        ..paymentStatusPaid = 1),
  'order-details': () => OrderDetailsScreen(orderId: _order),
  'order-step': () => _withAnOrder((BuildContext context, Order order) =>
      OrderStepSheetWidget.show(context,
          order: order, step: OrderStep.after(order)!)),
  'order-reach': () => _withAnOrder(ReachCustomerSheetWidget.show),
  'order-cancel': () => _withAnOrder(CancelOrderSheetWidget.show),
  'order-setup': () => _OverAnOrder(
      open: (BuildContext context, Order order) => OrderSetupBottomSheet.show(
          context,
          order: order,
          isOnlyDigital: false)),
  'refund-details': () => RefundDetailsScreen(
      refundModel: RefundModel(id: _refund), fromNotification: true),
  'refund-approve': () => _withARefund(RefundDecisionSheetWidget.approve),
  'refund-reject': () => _withARefund(RefundDecisionSheetWidget.reject),
  'refund-period': () => _Over(
      page: const RefundScreen(fromNotification: false),
      open: (BuildContext context) => showLavkooSheet<void>(context,
          (_) => const RefundPeriodSheetWidget(chosen: RefundPeriod.thisWeek))),
  'refund-log': () => _Over(
        page: const ChangeLogWidget(paidBy: 'cash_on_delivery'),
        open: (BuildContext context) async {
          final RefundController refunds = context.read<RefundController>();
          await refunds.getSingleRefundModel(context, _refund);
          if (!context.mounted) return;
          await refunds.getRefundReqInfo(
              context, refunds.refundModel!.orderDetailsId);
        },
      ),
  'return-details': () => ReturnDetailsScreen(returnId: _return),
  'return-receive': () => _overAReturn(ReceiveReturnSheetWidget.show),
  'return-on-its-way': () => _overAReturn(ReturnOnItsWaySheetWidget.show),
  'return-reject': () => _overAReturn(RejectReturnSheetWidget.show),
  'order-edit': () => const _TheSlip(),
  'order-edit-changed': () => const _TheSlip(then: _correct),
  'order-edit-save': () => const _TheSlip(then: _correct),
  'order-edit-add': () => _TheSlip(
      then: (BuildContext context) => showLavkooSheet<void>(
          context, (_) => EditProductSearchSuggestion(orderId: _order))),
  'order-edit-kinds': () => _TheSlip(then: (BuildContext context) async {
        final Product product = await _productOfTheShop(context);
        if (context.mounted) {
          await showLavkooSheet<void>(context,
              (_) => EditProductCartBottomSheetWidget(product: product));
        }
      }),
  'order-address': () => _OverAnOrder(
      open: (BuildContext context, Order order) => _write(
          context, order.shippingAddressData ?? order.billingAddressData!)),
  'order-address-empty': () => const EditAddressScreen(orderId: '0'),
  'order-map': () =>
      const SelectLocationScreen(initialPosition: LatLng(24.7136, 46.6753)),
  'order-place-search': () => _Over(
      page: const SelectLocationScreen(),
      open: (BuildContext context) => LocationSearchDialogWidget.show(context)),
  'product-details': _theProduct,
  'product-reviews': _theProduct,
  'product-stock': _theProduct,
  'product-files': _theProduct,
  'product-actions': () => _withAProduct((Product product) =>
      ProductActionsWidget(product: product, onStock: () {})),
  'product-delete': () => _withAProduct(
      (Product product) => DeleteProductSheetWidget(product: product)),
  'product-restock': () => _withAProduct((Product product) =>
      LimitedStockQuantityUpdateDialogWidget(product: product)),
  'stock-adjust': _theProduct,
  'form-new-basics': () => const AddProductTabView(),
  'form-new-missing': () => const AddProductTabView(),
  'form-new-pictures': () => const AddProductTabView(),
  'form-new-kinds': () => const AddProductTabView(),
  'form-new-price': () => const AddProductTabView(),
  'form': _theForm,
  'form-basics': _theForm,
  'form-pictures': _theForm,
  'form-kinds': _theForm,
  'form-files': _theForm,
  'form-price': _theForm,
  'form-price-alone': _theForm,
  'form-search': _theForm,
  'form-search-message': _theForm,
  'form-pen-name': _theForm,
  'form-pen-price': _theForm,
  'form-pen-search': _theForm,
  'form-helper': () => const AddProductTabView(),
  'form-helper-words': () => const AddProductTabView(),
  'form-helper-picture': () => const AddProductTabView(),
  'barcode': () => _OfTheShop(
      page: (Product product) => BarCodeGenerateScreen(product: product)),
  'invoice': () => InVoiceScreen(orderId: _order),
  'invoice-print': () => _Over(
      page: InVoiceScreen(orderId: _order),
      open: (BuildContext context) async {
        final CartController till = context.read<CartController>();
        await till.getInvoiceData(_order);
        till.setBluetoothMacAddress('00:00:00:00:00:01');
        if (!context.mounted) return;
        await showLavkooSheet<void>(
            context,
            (_) => InVoicePrintScreen(
                sale: till.invoice!,
                shop: context.read<ShopController>().shopModel,
                orderId: _order,
                printer: const _PrintersOfTheCounter()));
      }),
};

/// Two printers, one of them connected: the pictures are drawn where there is no Bluetooth.
class _PrintersOfTheCounter extends ReceiptPrinter {
  const _PrintersOfTheCounter();

  @override
  Future<bool> askForLeave() async => true;

  @override
  Future<List<BluetoothInfo>> get paired async => <BluetoothInfo>[
        BluetoothInfo(name: 'XP-P323B', macAdress: '00:00:00:00:00:01'),
        BluetoothInfo(name: 'Counter 58', macAdress: '00:00:00:00:00:02'),
      ];

  @override
  Future<bool> get isConnected async => true;
}

/// The words that are touched one after the other on a page before it is drawn.
const Map<String, List<String>> touchedOnThePagesOfTheCounter =
    <String, List<String>>{
  'product-reviews': <String>['reviews'],
  'product-stock': <String>['stock'],
  'stock-adjust': <String>['stock', 'correct_stock'],
  'form-new-basics': <String>['chapter_basics'],
  'form-new-missing': <String>['chapter_basics', 'next: chapter_pictures'],
  'form-new-pictures': <String>['chapter_pictures', 'next: chapter_kinds'],
  'form-new-kinds': <String>['chapter_kinds', 'comes_in_shades_or_sizes'],
  'form-new-price': <String>['chapter_price', 'next: chapter_search'],
  'form-basics': <String>['chapter_basics'],
  'form-pictures': <String>['chapter_pictures'],
  'form-kinds': <String>['chapter_kinds'],
  'form-files': <String>['chapter_files'],
  'form-price': <String>['chapter_price'],
  'form-price-alone': <String>['chapter_price_alone'],
  'form-search': <String>['chapter_search'],
  'form-search-message': <String>[
    'chapter_search',
    'in_a_message',
    'how_much_may_be_shown',
  ],
  'form-pen-name': <String>[
    'chapter_basics',
    'button ask_the_helper: product_name',
    'button ask_the_helper: its_place_in_the_shop',
  ],
  'form-pen-price': <String>[
    'chapter_price',
    'button ask_the_helper: pricing_and_others',
  ],
  'form-pen-search': <String>[
    'chapter_search',
    'button ask_the_helper: product_seo',
  ],
  'form-helper': <String>['the_helper_can_begin'],
  'form-helper-words': <String>[
    'the_helper_can_begin',
    'generate_product_name'
  ],
  'form-helper-picture': <String>['the_helper_can_begin', 'from_a_picture'],
  'order-edit-save': <String>['save_changes'],
  'order-address-empty': <String>['save_the_address'],
};

void _write(BuildContext context, BillingAddressData address) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => EditAddressScreen(
              orderId: '$_order',
              address: address.address,
              city: address.city,
              zip: address.zip,
              name: address.contactPersonName,
              number: address.phone,
              lat: address.latitude,
              lng: address.longitude,
            )));

/// The list of orders as it opens with one of its stops chosen.
class _OrdersAt extends StatefulWidget {
  const _OrdersAt({required this.tab, this.narrow, this.isFilterOpen = false});

  final int tab;
  final void Function(OrderListFilterModel filter)? narrow;
  final bool isFilterOpen;

  @override
  State<_OrdersAt> createState() => _OrdersAtState();
}

class _OrdersAtState extends State<_OrdersAt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final OrderController orders = context.read<OrderController>()
        ..setIndex(context, widget.tab);
      if (widget.narrow == null) return;
      widget.narrow!(orders.filterModel);
      if (widget.isFilterOpen) {
        showLavkooSheet<void>(
            context, (_) => const OrderListFilterBottomSheet());
      } else {
        orders.getOrderList(context, 1, orders.orderType, orders.filterModel);
      }
    });
  }

  @override
  void deactivate() {
    context
        .read<OrderController>()
        .resetFilters(notify: false, refreshOrderList: false);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) =>
      const OrderScreen(isBacButtonExist: true);
}

/// A page with something opened over it, as a hand would once the page is there.
class _Over extends StatefulWidget {
  const _Over({required this.page, required this.open});

  final Widget page;
  final Future<void> Function(BuildContext context) open;

  @override
  State<_Over> createState() => _OverState();
}

class _OverState extends State<_Over> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => widget.page;
}

/// A sheet about the first order of the list that waits, over that list.
Widget _withAnOrder(void Function(BuildContext context, Order order) open) =>
    _Over(
      page: const OrderScreen(isBacButtonExist: true),
      open: (BuildContext context) async {
        final OrderController orders = context.read<OrderController>();
        await orders.getOrderList(context, 1, 'pending', null);
        if (!context.mounted || orders.orderModel!.orders!.isEmpty) return;
        open(context, orders.orderModel!.orders!.first);
      },
    );

/// A sheet about the request for money that is asked for, over the list.
Widget _withARefund(
        void Function(BuildContext context, RefundModel refund) open) =>
    _Over(
      page: const RefundScreen(fromNotification: false),
      open: (BuildContext context) async {
        final RefundController refunds = context.read<RefundController>();
        await refunds.getRefundList(context);
        if (!context.mounted) return;
        open(
            context,
            refunds.refundList!
                .firstWhere((RefundModel refund) => refund.id == _refund));
      },
    );

/// A sheet about the return that is asked for, over its page.
Widget _overAReturn(
        void Function(BuildContext context, ReturnShipmentModel shipment)
            open) =>
    _Over(
      page: ReturnDetailsScreen(returnId: _return),
      open: (BuildContext context) async {
        final ReturnController returns = context.read<ReturnController>();
        await returns.getReturn(_return);
        if (context.mounted) open(context, returns.current!);
      },
    );

Widget _theProduct() => _OfTheShop(
    page: (Product product) => ProductDetailsScreen(productModel: product));

Widget _theForm() =>
    _OfTheShop(page: (Product product) => AddProductTabView(product: product));

/// A sheet about the product that is asked for, over the list of the goods.
Widget _withAProduct(Widget Function(Product product) sheet) => _Over(
      page: const ProductListMenuScreen(fromNotification: true),
      open: (BuildContext context) async {
        final Product product = await _productOfTheShop(context);
        if (context.mounted) {
          await showLavkooSheet<void>(context, (_) => sheet(product));
        }
      },
    );

/// The product as the list of the goods has it, which knows more of it than its own page is told.
Future<Product> _productOfTheShop(BuildContext context) async {
  final ProductController goods = context.read<ProductController>();
  final String seller = '${context.read<ProfileController>().userId}';
  // Twice round: a server that is busy may leave out a page the first time.
  for (int page = 1; page <= 40; page++) {
    await goods.getSellerProductList(seller, (page - 1) % 20 + 1, 'ar', '');
    for (final Product product
        in goods.sellerProductModel?.products ?? <Product>[]) {
      if (product.id == _product) return product;
    }
  }
  throw StateError('The shop has no product $_product');
}

/// A page that is opened with a product in hand.
class _OfTheShop extends StatefulWidget {
  const _OfTheShop({required this.page});

  final Widget Function(Product product) page;

  @override
  State<_OfTheShop> createState() => _OfTheShopState();
}

class _OfTheShopState extends State<_OfTheShop> {
  Product? _product;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final Product product = await _productOfTheShop(context);
      if (mounted) setState(() => _product = product);
    });
  }

  @override
  Widget build(BuildContext context) =>
      _product == null ? const SizedBox() : widget.page(_product!);
}

/// A sheet over the page of the order that is asked for, once it is read.
class _OverAnOrder extends StatefulWidget {
  const _OverAnOrder({required this.open});

  final void Function(BuildContext context, Order order) open;

  @override
  State<_OverAnOrder> createState() => _OverAnOrderState();
}

class _OverAnOrderState extends State<_OverAnOrder> {
  late final OrderDetailsController _details =
      context.read<OrderDetailsController>()..addListener(_openOnce);
  bool _isOpen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _openOnce();
  }

  void _openOnce() {
    final Order? order = _details.orderDetails?.firstOrNull?.order;
    if (_isOpen || order == null || _details.orderStatusList.isEmpty) return;
    _isOpen = true;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => widget.open(context, order));
  }

  @override
  void dispose() {
    _details.removeListener(_openOnce);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OrderDetailsScreen(orderId: _order);
}

/// The goods of the order that is asked for, to be corrected.
class _TheSlip extends StatefulWidget {
  const _TheSlip({this.then});

  /// What a hand does once the page is there.
  final Future<void> Function(BuildContext context)? then;

  @override
  State<_TheSlip> createState() => _TheSlipState();
}

class _TheSlipState extends State<_TheSlip> {
  bool _isRead = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<OrderDetailsController>().getOrderDetails('$_order');
      if (!mounted) return;
      setState(() => _isRead = true);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => widget.then?.call(context));
    });
  }

  @override
  Widget build(BuildContext context) => _isRead
      ? EditProductScreen(
          orderDetails: context.read<OrderDetailsController>().orderDetails!)
      : const SizedBox();
}

/// One more of the first line, and a product that the order did not hold.
Future<void> _correct(BuildContext context) async {
  final OrderEditController edit = context.read<OrderEditController>();
  final Product product = await _productOfTheShop(context);
  edit
    ..setQuantity(edit.lines.first, edit.lines.first.quantity + 1)
    ..addToCart(product, ProductChoice.of(product).first, 1);
}
