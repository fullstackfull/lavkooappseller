import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/services/control_tower_service_interface.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/home/domain/services/seller_analytics_service_interface.dart';

/// The periods the sales of a shop are read over. Each is named the way the server knows it, which is
/// also the key of its word.
enum FiguresOver {
  week('this_week'),
  month('this_month'),
  year('this_year');

  const FiguresOver(this.key);

  final String key;
}

/// What the shop sold today, on the days before and in the period that is read, one currency at a time.
///
/// A server that does not know these figures is asked for its briefing of the day instead, and says
/// nothing about it: the home then draws what there is.
class ShopFiguresController extends ChangeNotifier {
  ShopFiguresController({
    required this.analytics,
    required this.controlTower,
    this.now = DateTime.now,
  });

  final SellerAnalyticsServiceInterface analytics;
  final ControlTowerServiceInterface controlTower;
  final DateTime Function() now;

  static const int daysDrawn = 14;

  /// Why nothing came, where trying again may help. Another refusal means that the role may not read the
  /// figures, and its home has no place for them.
  static const Set<String> _worthAnotherTry = <String>{
    'no_internet_connection',
    'connection_timeout',
    'server_error',
    'service_unavailable',
    'too_many_requests',
    'something_went_wrong',
  };

  ShopFigures? _today;
  ShopFigures? _lately;
  final Map<FiguresOver, ShopFigures> _over = <FiguresOver, ShopFigures>{};
  final Map<FiguresOver, String> _unreadOver = <FiguresOver, String>{};
  DailyBriefingModel? _briefing;
  String? _currency;
  String? _whyUnread;
  bool _wasRead = false;
  int _asked = 0;

  /// Today beside yesterday until the same hour.
  ShopFigures? get today => _today;

  /// Every day of the last two weeks, and tomorrow, which has not come: so the last day with a figure is
  /// the one the server calls today, wherever the phone is.
  ShopFigures? get lately => _lately;

  /// Only where the server does not know the figures.
  DailyBriefingModel? get briefing => _briefing;

  /// Whether an answer came, whatever it was. Until then the page shows where the figures will stand.
  bool get wasRead => _wasRead;

  /// The key of the words for why nothing could be read.
  String? get whyUnread => _whyUnread;

  ShopFigures? over(FiguresOver period) => _over[period];

  String? whyUnreadOver(FiguresOver period) => _unreadOver[period];

  /// The kinds of products there is enough of, little of and nothing of. The same in every period.
  StockFigures? get stock => _lately?.stock;

  List<String> get currencies => <String>[
        if (_lately != null)
          for (final MoneyFigures money in _lately!.sales) money.currency
        else
          for (final CurrencyFiguresModel sold
              in _briefing?.revenueByCurrency ?? const <CurrencyFiguresModel>[])
            sold.currencyCode,
      ];

  /// The currency that is read now. Two of them are never added.
  String? get currency {
    final List<String> offered = currencies;

    return offered.contains(_currency) ? _currency : offered.firstOrNull;
  }

  void choose(String currency) {
    if (currency == this.currency) return;
    _currency = currency;
    notifyListeners();
  }

  Future<void> load() async {
    final int asked = ++_asked;
    final DateTime last = now();
    final (ApiResponse today, ApiResponse lately, ApiResponse month) = await (
      _ask(<String, String>{'period': 'today'}),
      _ask(<String, String>{
        'period': 'custom_date',
        'from': _day(DateTime(last.year, last.month, last.day - daysDrawn)),
        'to': _day(DateTime(last.year, last.month, last.day + 1)),
      }),
      _ask(<String, String>{'period': FiguresOver.month.key}),
    ).wait;
    if (asked != _asked) return;

    final ShopFigures? days = _read(lately);
    final ApiResponse? briefing =
        days == null ? await controlTower.getBriefing() as ApiResponse : null;
    if (asked != _asked) return;

    _today = _read(today);
    _lately = days;
    _over.clear();
    _unreadOver.clear();
    _keep(FiguresOver.month, month);
    _briefing = _answered(briefing, DailyBriefingModel.fromJson);
    _whyUnread =
        days == null && _briefing == null ? _worthTrying(lately) : null;
    _wasRead = true;
    notifyListeners();
  }

  /// Reads a period that was not read yet, or was asked for in vain.
  Future<void> readOver(FiguresOver period) async {
    if (_over.containsKey(period)) return;
    final int asked = _asked;
    if (_unreadOver.remove(period) != null) notifyListeners();
    final ApiResponse answer =
        await _ask(<String, String>{'period': period.key});
    if (asked != _asked) return;

    _keep(period, answer);
    notifyListeners();
  }

  /// What another shop, or another market, had.
  void forget() {
    _asked++;
    _today = null;
    _lately = null;
    _over.clear();
    _unreadOver.clear();
    _briefing = null;
    _currency = null;
    _whyUnread = null;
    _wasRead = false;
    notifyListeners();
  }

  void _keep(FiguresOver period, ApiResponse answer) {
    final ShopFigures? figures = _read(answer);
    if (figures != null) {
      _over[period] = figures;
    } else {
      _unreadOver[period] = _worthTrying(answer) ?? 'something_went_wrong';
    }
  }

  Future<ApiResponse> _ask(Map<String, String> period) async =>
      await analytics.getFigures(period) as ApiResponse;

  static ShopFigures? _read(ApiResponse answer) =>
      _answered(answer, ShopFigures.fromJson);

  static T? _answered<T>(
      ApiResponse? answer, T Function(Map<String, dynamic>) read) {
    final Object? body = answer?.response?.data;

    return answer?.response?.statusCode == 200 && body is Map
        ? read(Map<String, dynamic>.from(body))
        : null;
  }

  static String? _worthTrying(ApiResponse answer) =>
      _worthAnotherTry.contains(answer.error) ? answer.error as String : null;

  /// A calendar day the way the server reads one, in digits it knows whatever the language of the app.
  static String _day(DateTime moment) =>
      '${moment.year}-${'${moment.month}'.padLeft(2, '0')}-${'${moment.day}'.padLeft(2, '0')}';
}
