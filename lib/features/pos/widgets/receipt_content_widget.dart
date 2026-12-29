import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/receipt_sum.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a receipt is written with: the inks of the page, or black alone where a thermal printer burns it into the paper and
/// thin or pale letters would not hold.
class ReceiptInk {
  const ReceiptInk({
    required this.text,
    required this.quiet,
    required this.line,
    this.figure,
  });

  ReceiptInk.ofThePage(LavkooPalette palette)
      : this(
            text: palette.text,
            quiet: palette.mutedText,
            line: palette.strongBorder);

  static const ReceiptInk printed = ReceiptInk(
      text: Colors.black, quiet: Colors.black, line: Colors.black, figure: 600);

  final Color text;
  final Color quiet;
  final Color line;

  /// How heavy the figures are, where the thin ones of the page will not do.
  final double? figure;
}

/// Everything a customer reads on the receipt of the counter, the same on the screen and on paper: who sold it, under which
/// number and when, each product, and what it came to. The currency is named once, at the total.
class ReceiptContentWidget extends StatelessWidget {
  const ReceiptContentWidget({
    super.key,
    required this.shop,
    required this.sale,
    required this.sum,
    required this.orderId,
    required this.ink,
  });

  final ShopModel? shop;
  final InvoiceModel? sale;
  final ReceiptSum sum;
  final int? orderId;
  final ReceiptInk ink;

  @override
  Widget build(BuildContext context) {
    final InvoiceModel? sale = this.sale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ..._whoSoldIt(context),
        LavkooDottedLineWidget(color: ink.line),
        ..._numbers(context),
        LavkooDottedLineWidget(color: ink.line),
        for (final InvoiceLine line in sale?.lines ?? const <InvoiceLine>[])
          _Goods(line: line, ink: ink),
        LavkooDottedLineWidget(color: ink.line),
        _amount(context, 'subtotal', sum.goods),
        if (sum.discount > 0)
          _amount(context, 'product_discount', -sum.discount),
        if (sum.coupon > 0) _amount(context, 'coupon_discount', -sum.coupon),
        if (sum.extraDiscount > 0)
          _amount(context, 'extra_discount', -sum.extraDiscount),
        _amount(context, 'tax', sum.tax),
        const SizedBox(height: 4),
        _line(
          Text(getTranslated('total', context)!,
              style: LavkooType.words(18, FontWeight.w800, ink.text)),
          LavkooFigureText(PriceConverter.convertPrice(context, sum.total),
              size: 26, weight: ink.figure, color: ink.text),
        ),
        LavkooDottedLineWidget(color: ink.line),
        _line(
          _named(context, 'payment_method'),
          Text(getTranslated(sale?.paymentMethod ?? 'cash', context)!,
              style: LavkooType.words(15, FontWeight.w700, ink.text)),
        ),
        _amount(context, 'paid_amount', sum.paid),
        _amount(context, 'change_amount', sum.change),
      ],
    );
  }

  List<Widget> _whoSoldIt(BuildContext context) {
    final String phone = shop?.contact ?? '';

    return <Widget>[
      LavkooNameText(shop?.name ?? '',
          align: TextAlign.center,
          style: LavkooType.words(19, FontWeight.w800, ink.text)
              .copyWith(height: 1.35)),
      const SizedBox(height: 2),
      for (final String line in <String>[
        if (phone.isNotEmpty)
          '${getTranslated('phone', context)}: ${lavkooApart(phone)}',
        for (final InvoiceIssuerLine line
            in sale?.issuerLines ?? const <InvoiceIssuerLine>[])
          line.asPrinted,
      ])
        Text(line, textAlign: TextAlign.center, style: _quiet),
    ];
  }

  /// Where the company numbers its invoices, the number of the order is not called an invoice as well.
  List<Widget> _numbers(BuildContext context) {
    final String? number = sale?.invoiceNumber;
    final TextStyle strong =
        LavkooType.words(15, FontWeight.w700, ink.text).copyWith(height: 1.6);

    return <Widget>[
      Text(
          '${getTranslated(number == null ? 'invoice' : 'order_id', context)}: $orderId',
          style: strong),
      if (number != null)
        Text('${getTranslated('invoice_number', context)}: $number',
            style: strong),
      if (sale?.createdAt != null)
        Text(DayNames.dayAndHour(context, sale!.createdAt), style: _quiet),
    ];
  }

  TextStyle get _quiet =>
      LavkooType.words(14, FontWeight.w500, ink.quiet).copyWith(height: 1.6);

  Widget _named(BuildContext context, String word) =>
      Text(getTranslated(word, context)!,
          style: LavkooType.words(14.5, FontWeight.w500, ink.quiet));

  Widget _amount(BuildContext context, String word, double amount) => _line(
        _named(context, word),
        LavkooFigureText(
            '${amount < 0 ? '- ' : ''}${PriceConverter.convertPriceWithoutMark(context, amount.abs())}',
            size: 16.5,
            weight: ink.figure,
            color: ink.text),
      );

  Widget _line(Widget words, Widget figure) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: LavkooFairLineWidget(words: words, figure: figure),
      );
}

class _Goods extends StatelessWidget {
  const _Goods({required this.line, required this.ink});

  final InvoiceLine line;
  final ReceiptInk ink;

  @override
  Widget build(BuildContext context) {
    String money(double amount) =>
        PriceConverter.convertPriceWithoutMark(context, amount);
    final TextStyle quiet =
        LavkooType.words(14, FontWeight.w500, ink.quiet).copyWith(height: 1.5);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: LavkooFairLineWidget(
        words: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooNameText(line.name ?? getTranslated('product', context)!,
                style: LavkooType.words(15, FontWeight.w700, ink.text)
                    .copyWith(height: 1.4)),
            if (line.kind.isNotEmpty) LavkooNameText(line.kind, style: quiet),
            Text('${line.quantity} × ${money(line.price)}',
                textDirection: TextDirection.ltr, style: quiet),
          ],
        ),
        figure: LavkooFigureText(money(line.total),
            size: 17, weight: ink.figure, color: ink.text),
      ),
    );
  }
}

/// The last word of the paper.
class ReceiptThanksWidget extends StatelessWidget {
  const ReceiptThanksWidget({super.key, required this.ink});

  final ReceiptInk ink;

  @override
  Widget build(BuildContext context) =>
      Text(getTranslated('thank_you', context)!,
          textAlign: TextAlign.center,
          style: LavkooType.words(17, FontWeight.w800, ink.text));
}
