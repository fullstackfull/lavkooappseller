import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart'
    show Shipping;
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';

/// The page of the tax report never opened for a shop with an order of an address book kept with 1 and 0, and a shop that sells in two
/// currencies was shown a total of zero.
void main() {
  final VatReportModel report = VatReportModel.fromJson(<String, dynamic>{
    'total_tax': 0,
    'total_orders': 2,
    'total_order_amount': 0,
    'total_size': 2,
    'limit': '10',
    'offset': '1',
    'type_wise_taxes_list': <dynamic>[
      <String, dynamic>{
        'name': 'Order Tax',
        'data': <dynamic>[
          <String, dynamic>{
            'name': 'VAT',
            'tax_rate': 5,
            'total_amount': 0,
            'total_amount_by_currency': <dynamic>[
              <String, dynamic>{'currency_code': 'AED', 'total_amount': 97.62},
              <String, dynamic>{'currency_code': 'SAR', 'total_amount': 42.36},
            ],
          },
        ],
      },
    ],
    'order_transactions': <dynamic>[
      <String, dynamic>{
        'order_id': 7,
        'order_amount': 444.94,
        'tax': 21.19,
        'vat_amount_formats': <String, dynamic>{
          'total_vat_amount': 21.19,
          'all_vat_groups': <dynamic>[],
          'currency_code': 'AED'
        },
        'order': <String, dynamic>{
          'id': 7,
          'is_guest': 0,
          'is_pause': '0',
          'checked': 1,
          'admin_commission': '37.49',
          'discount_amount': 7.41,
          'paid_amount': 444.94,
          'shipping_cost': 18.5,
          'extra_discount': 0,
          'shipping_address_data': <String, dynamic>{
            'id': 3,
            'customer_id': 5,
            'is_guest': 1
          },
        },
      },
    ],
    'totals_by_currency': <dynamic>[
      <String, dynamic>{
        'currency_code': 'AED',
        'total_orders': 1,
        'total_order_amount': 444.94,
        'total_tax': 21.19
      },
      <String, dynamic>{
        'currency_code': 'SAR',
        'total_orders': 1,
        'total_order_amount': '324.73',
        'total_tax': 42.36
      },
    ],
  });

  test('a flag kept as 1 or 0 is read', () {
    expect(report.orderTransactions!.single.order!.isGuest, isFalse);
    expect(report.orderTransactions!.single.order!.checked, isTrue);
  });

  test('the amounts of an order are read with their decimals', () {
    final Order order = report.orderTransactions!.single.order!;
    expect((
      order.adminCommission,
      order.discountAmount,
      order.paidAmount,
      order.shippingCost,
      order.extraDiscount
    ), (
      37.49,
      7.41,
      444.94,
      18.5,
      0.0
    ));
    expect(
        Shipping.fromJson(
            <String, dynamic>{'id': 5, 'cost': '1.47500000000000000000'}).cost,
        1.475);
    expect(Shipping.fromJson(<String, dynamic>{'id': 5, 'cost': 1.475}).cost,
        1.475);
  });

  test('an order and each total name their currency', () {
    expect(report.orderTransactions!.single.currencyCode, 'AED');
    expect(
        report.totalsByCurrency.map((VatTotals one) =>
            (one.currencyCode, one.totalTax, one.totalOrderAmount)),
        <(String, double, double)>[
          ('AED', 21.19, 444.94),
          ('SAR', 42.36, 324.73)
        ]);
    expect(
        report.typeWiseTaxesList!.single.data!.single.amounts
            .map((({String currencyCode, double amount}) one) => one.amount),
        <double>[97.62, 42.36]);
  });
}
