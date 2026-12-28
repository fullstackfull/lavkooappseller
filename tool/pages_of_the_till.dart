import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/di_container.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/product_scan_refusal_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/unsent_sale_authority.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/unsent_sale_server.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/add_new_customer_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/hold_order_page.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/ambiguous_code_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/category_filter_botto_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/failed_sales_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/hold_order_product_list_popup.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/offline_sales_banner.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/product_variation_selection_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

/// The till and its sheets, for `tool/draw_the_app_test.dart`, which puts two products on the bill before it opens them.
final Map<String, Widget Function()> pagesOfTheTill =
    <String, Widget Function()>{
  'pos-cart': () => const PosScreen(),
  'pos-line': () => const PosScreen(),
  'pos-pay': () => const PosScreen(),
  'pos-discount': () => const PosScreen(),
  'pos-coupon': () => const PosScreen(),
  'pos-kinds': () => _sheet(Builder(
      builder: (BuildContext context) =>
          CartBottomSheetWidget(product: _withKinds(_goodsOf(context).first)))),
  'pos-departments': () => _sheet(const CategoryFilterBottomSheetWidget()),
  'pos-held': () => const _HeldSales(child: HoldOrderScreen()),
  'pos-held-goods': () => _HeldSales(
      child: _sheet(Consumer<CartController>(
          builder: (_, CartController till, __) => HoldOrderProductListPopup(
              sale: till.customerCartList.last,
              name: till.customerCartList.last.customerName ?? '',
              onGoOn: () {})))),
  'pos-customer': () => const CustomerSearchScreen(),
  'pos-new-customer': () => const AddNewCustomerScreen(),
  'pos-offline': () => const _UnsentSales(
      child: Scaffold(
          body: SafeArea(
              child: Column(children: <Widget>[OfflineSalesBanner()])))),
  'pos-unsent': () => _UnsentSales(child: _sheet(const FailedSalesSheet())),
  'pos-write-off': () => _UnsentSales(child: _sheet(const FailedSalesSheet())),
  'pos-shared-code': () => _sheet(_sharedCode(canChooseCountry: true)),
  'pos-shared-code-list': () => _sheet(_sharedCode(canChooseCountry: false)),
};

/// The words that are touched one after the other on a page of the till before it is drawn.
const Map<String, List<String>> touchedOnThePagesOfTheTill =
    <String, List<String>>{
  'pos-pay': <String>['take_the_payment'],
  'pos-discount': <String>['extra_discount'],
  'pos-coupon': <String>['coupon'],
  'pos-write-off': <String>['write_off_sale'],
};

Widget _sheet(Widget sheet) => Scaffold(
    body: Align(
        alignment: Alignment.bottomCenter,
        child: BottomSheet(
            enableDrag: false, onClosing: () {}, builder: (_) => sheet)));

List<Product> _goodsOf(BuildContext context) =>
    Provider.of<ProductController>(context, listen: false)
        .posProductModel!
        .products!;

/// A product of the till, as if it were sold in shades and sizes.
Product _withKinds(Product product) => Product.fromJson(<String, dynamic>{
      ...product.toJson(),
      'colors_formatted': <Map<String, String>>[
        <String, String>{'name': 'Forest', 'code': '#053522'},
        <String, String>{'name': 'Rose', 'code': '#D9A3AD'},
        <String, String>{'name': 'Ivory', 'code': '#F7F4EA'},
      ],
      'choice_options': <Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'choice_1',
          'title': 'Size',
          'options': <String>['30 ml', '50 ml', '100 ml'],
        },
      ],
      'variation': <Map<String, dynamic>>[
        for (final String shade in <String>['Forest', 'Rose', 'Ivory'])
          for (final (String size, int left) in <(String, int)>[
            ('30ml', 18),
            ('50ml', 3),
            ('100ml', shade == 'Rose' ? 0 : 9),
          ])
            <String, dynamic>{
              'type': '$shade-$size',
              'price': size == '30ml' ? 38.5 : 62,
              'sku': '$shade-$size',
              'qty': left,
            },
      ],
      'digital_variation': null,
    });

AmbiguousCodeSheetWidget _sharedCode({required bool canChooseCountry}) =>
    AmbiguousCodeSheetWidget(
      candidates: <ScanCandidateModel>[
        const ScanCandidateModel(
            id: 1, name: 'سيروم الورد 30 مل', country: 'SA'),
        ScanCandidateModel(
            id: 2,
            name: canChooseCountry ? 'سيروم الورد 30 مل' : 'سيروم الورد 50 مل',
            country: canChooseCountry ? 'KW' : 'SA'),
        if (canChooseCountry)
          const ScanCandidateModel(
              id: 3, name: 'سيروم الورد 30 مل', country: 'OM'),
      ],
      canChooseCountry: canChooseCountry,
      onCountryChosen: (_) {},
      onOpenProductList: () {},
    );

/// Three sales on the spike: one of a customer without an account, and two of customers the shop knows.
class _HeldSales extends StatefulWidget {
  const _HeldSales({required this.child});

  final Widget child;

  @override
  State<_HeldSales> createState() => _HeldSalesState();
}

class _HeldSalesState extends State<_HeldSales> {
  late final CartController _till =
      Provider.of<CartController>(context, listen: false);
  late final List<TemporaryCartListModel> _held;

  @override
  void initState() {
    super.initState();
    final List<CartModel> goods = <CartModel>[
      for (final Product product in _goodsOf(context).take(5))
        CartModel.of(product, quantity: 1 + product.id! % 3)
    ];
    final DateTime now = DateTime.now();
    _held = <TemporaryCartListModel>[
      TemporaryCartListModel(
          userId: 41,
          userIndex: 1,
          customerName: 'Sara Ali',
          phoneNumber: '+966 50 000 0001',
          heldAt: now.subtract(const Duration(hours: 3)),
          cart: goods.sublist(0, 1)),
      TemporaryCartListModel(
          userId: PosCustomerId.newHeldWalkInId(Random(7)),
          userIndex: 2,
          customerName:
              PosCustomerId.heldWalkInName(PosCustomerId.walkInName, 48213),
          heldAt: now.subtract(const Duration(minutes: 40)),
          cart: goods.sublist(1, 3)),
      TemporaryCartListModel(
          userId: 43,
          userIndex: 3,
          customerName: 'نورة العتيبي',
          phoneNumber: '+966 50 000 0002',
          heldAt: now.subtract(const Duration(minutes: 4)),
          cart: goods),
    ];
    _till.customerCartList.addAll(_held);
  }

  @override
  void dispose() {
    _till.customerCartList.removeWhere(_held.contains);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Sales that did not reach the server: one it refused, one that has waited for days, one another person took.
class _UnsentSales extends StatefulWidget {
  const _UnsentSales({required this.child});

  final Widget child;

  @override
  State<_UnsentSales> createState() => _UnsentSalesState();
}

class _UnsentSalesState extends State<_UnsentSales> {
  static const String _queue = 'offline_pos_orders';

  late final Future<OfflineSalesController> _outbox = _filled();

  Future<OfflineSalesController> _filled() async {
    final SharedPreferences device = sl();
    await device.setStringList(_queue, <String>[
      _sale('1', 'نورة العتيبي', 184.5,
          hours: 2,
          takenBy: UnsentSaleAuthority.owner,
          why: 'المنتج «Velvet Lipstick» غير متوفر بالكمية المطلوبة'),
      _sale('2', PosCustomerId.walkInName, 62,
          hours: 24 * 9, takenBy: UnsentSaleAuthority.owner),
    ]);
    final OfflineSalesController outbox = OfflineSalesController(
      cartServiceInterface: sl(),
      sharedPreferences: device,
      server: _OwnerOfTheShop(),
      hasSession: () => true,
      signedInSellerId: () => 'shop',
      storefrontsEnabled: false,
    );
    // ignore: invalid_use_of_visible_for_testing_member
    outbox.loadFromStorage();
    await outbox.readAuthority();
    await device.remove(_queue);

    return outbox;
  }

  String _sale(String id, String customer, double amount,
          {required int hours, required String takenBy, String? why}) =>
      PendingPosOrder(
        id: id,
        body: const <String, dynamic>{},
        createdAt: DateTime.now().subtract(Duration(hours: hours)),
        orderAmount: amount,
        customerName: customer,
        attempts: why == null ? 0 : 99,
        lastError: why,
        idempotencyKey: 'sale-$id',
        sellerId: 'shop',
        takenBy: takenBy,
      ).encode();

  @override
  Widget build(BuildContext context) => FutureBuilder<OfflineSalesController>(
        future: _outbox,
        builder: (_, AsyncSnapshot<OfflineSalesController> outbox) =>
            outbox.hasData
                ? ChangeNotifierProvider<OfflineSalesController>.value(
                    value: outbox.data!, child: widget.child)
                : const SizedBox.shrink(),
      );
}

/// Tells the outbox that the owner is signed in, without asking anybody.
class _OwnerOfTheShop implements UnsentSaleServer {
  @override
  Future<UnsentSaleAuthority?> authority() async => const UnsentSaleAuthority(
      serverTakesWriteOffs: true,
      person: UnsentSaleAuthority.owner,
      isOwner: true);

  @override
  Future<WriteOffAnswer> writeOff(PendingPosOrder sale,
          {required String reason, required String amountAsShown}) async =>
      WriteOffAnswer.writtenOff;
}
