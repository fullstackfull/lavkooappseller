/// What the shop sold in a period, as the server counted it, beside the same length of time before it.
///
/// Money of two currencies is never added: there is one [MoneyFigures] for each. In every line of
/// figures null is an hour, a day or a month that has not come yet, which is not a zero.
class ShopFigures {
  const ShopFigures({
    required this.period,
    required this.orders,
    required this.sales,
    this.hours,
    this.bestSellers,
    this.stock,
  });

  final FiguresPeriod period;
  final OrderFigures orders;
  final List<MoneyFigures> sales;
  final HoursOfOrdering? hours;

  /// Null for a role that opens neither the report of the products nor that of the stock.
  final List<BestSeller>? bestSellers;
  final StockFigures? stock;

  MoneyFigures? moneyIn(String? currency) {
    for (final MoneyFigures money in sales) {
      if (money.currency == currency) return money;
    }
    return null;
  }

  factory ShopFigures.fromJson(Map<String, dynamic> json) => ShopFigures(
        period: FiguresPeriod.fromJson(_map(json['period'])),
        orders: OrderFigures.fromJson(_map(json['orders'])),
        sales: _maps(json['sales']).map(MoneyFigures.fromJson).toList(),
        hours: json['hours'] is Map
            ? HoursOfOrdering.fromJson(_map(json['hours']))
            : null,
        bestSellers: json['products'] is List
            ? _maps(json['products']).map(BestSeller.fromJson).toList()
            : null,
        stock: json['stock'] is Map
            ? StockFigures.fromJson(_map(json['stock']))
            : null,
      );
}

/// The words of a period, as the server writes them for its reader.
class FiguresPeriod {
  const FiguresPeriod({
    this.words,
    this.before,
    this.marks = const <String>[],
    this.longLabels = const <String>[],
  });

  final String? words;
  final String? before;

  /// The name of every place under a chart, and the same in full.
  final List<String> marks;
  final List<String> longLabels;

  factory FiguresPeriod.fromJson(Map<String, dynamic> json) => FiguresPeriod(
        words: _text(json['words']),
        before: _text(json['before']),
        marks: _texts(json['marks']),
        longLabels: _texts(json['long_labels']),
      );
}

class OrderFigures {
  const OrderFigures(
      {this.count = 0, this.change, this.series = const <double?>[]});

  final int count;
  final double? change;
  final List<double?> series;

  factory OrderFigures.fromJson(Map<String, dynamic> json) => OrderFigures(
        count: _number(json['value'])?.round() ?? 0,
        change: _number(json['change']),
        series: _numbers(json['series']),
      );
}

class MoneyFigures {
  const MoneyFigures({
    required this.currency,
    required this.value,
    required this.text,
    this.before,
    this.beforeText,
    this.change,
    this.series = const <double?>[],
    this.seriesBefore = const <double?>[],
    this.backSeries = const <double?>[],
    this.paidOrders,
    this.averageText,
    this.back,
    this.backText,
  });

  final String currency;
  final double value;

  /// The total as the server writes it.
  final String text;
  final double? before;
  final String? beforeText;

  /// In percent. Null where there was nothing to be held against.
  final double? change;
  final List<double?> series;
  final List<double?> seriesBefore;

  /// What did not stay sold: returned, cancelled or not delivered.
  final List<double?> backSeries;
  final int? paidOrders;
  final String? averageText;
  final double? back;
  final String? backText;

  factory MoneyFigures.fromJson(Map<String, dynamic> json) => MoneyFigures(
        currency: _text(json['currency']) ?? '',
        value: _number(json['value']) ?? 0,
        text: _text(json['text']) ?? '',
        before: _number(json['before']),
        beforeText: _text(json['before_text']),
        change: _number(json['change']),
        series: _numbers(json['series']),
        seriesBefore: _numbers(json['series_before']),
        backSeries: _numbers(json['back_series']),
        paidOrders: _number(json['paid'])?.round(),
        averageText: _text(json['average_text']),
        back: _number(json['back']),
        backText: _text(json['back_text']),
      );
}

/// At what hour of which day people order: seven days from Sunday, each with its hours.
class HoursOfOrdering {
  const HoursOfOrdering(
      {required this.orders, required this.days, required this.words});

  final List<List<int>> orders;
  final List<String> days;
  final String? words;

  bool get isEmpty =>
      orders.every((List<int> day) => day.every((int count) => count == 0));

  factory HoursOfOrdering.fromJson(Map<String, dynamic> json) =>
      HoursOfOrdering(
        orders: <List<int>>[
          if (json['orders'] is List)
            for (final Object? day in json['orders'] as List<dynamic>)
              <int>[
                for (final double? count in _numbers(day)) count?.round() ?? 0
              ],
        ],
        days: _texts(json['days']),
        words: _text(json['words']),
      );
}

class BestSeller {
  const BestSeller({
    required this.id,
    required this.name,
    required this.image,
    required this.units,
    required this.amount,
    this.stock,
    this.series = const <double?>[],
  });

  final int id;
  final String name;
  final String image;
  final int units;

  /// As the server writes it, in the money it was sold in.
  final String amount;

  /// Null for what has no stock, as a file has none.
  final int? stock;
  final List<double?> series;

  /// How many days the stock lasts if the days to come sell like those of the period that have passed.
  int? get daysTheStockLasts => daysThatLast(stock);

  /// The same for what stands on the shelf now, which may have changed since the figures were read.
  int? daysThatLast(int? left) {
    final int passed = series.where((double? sold) => sold != null).length;
    if (left == null || units <= 0 || passed == 0) return null;

    return left * passed ~/ units;
  }

  factory BestSeller.fromJson(Map<String, dynamic> json) => BestSeller(
        id: _number(json['id'])?.round() ?? 0,
        name: _text(json['name']) ?? '',
        image: _text(json['image']) ?? '',
        units: _number(json['units'])?.round() ?? 0,
        amount: _text(json['amount']) ?? '',
        stock: _number(json['stock'])?.round(),
        series: _numbers(json['series']),
      );
}

/// How many products there is enough of, little of, and nothing of.
class StockFigures {
  const StockFigures({this.plenty = 0, this.low = 0, this.soldOut = 0});

  final int plenty;
  final int low;
  final int soldOut;

  int get total => plenty + low + soldOut;

  factory StockFigures.fromJson(Map<String, dynamic> json) => StockFigures(
        plenty: _number(json['plenty'])?.round() ?? 0,
        low: _number(json['low'])?.round() ?? 0,
        soldOut: _number(json['sold_out'])?.round() ?? 0,
      );
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

Iterable<Map<String, dynamic>> _maps(Object? value) =>
    value is List ? value.whereType<Map>().map(_map) : const [];

String? _text(Object? value) => value?.toString();

double? _number(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value');

List<double?> _numbers(Object? value) =>
    value is List ? value.map(_number).toList() : const <double?>[];

List<String> _texts(Object? value) => value is List
    ? value.map((Object? text) => '$text').toList()
    : const <String>[];
