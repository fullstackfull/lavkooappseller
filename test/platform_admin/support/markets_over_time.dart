import 'dart:math' as math;

import 'contract.dart';
import 'management_shell.dart';

/// Eight markets over a month, in the shape of the two answers the first page of the platform is made of. The numbers are
/// invented and always the same: large ones and ones with three decimals, a market with nothing in it, one with two currencies.
class MarketsOverTime {
  MarketsOverTime({this.days = 30, this.only, this.isArabic = false});

  final int days;

  /// The one market asked for.
  final String? only;

  /// The server writes its days in the language of its reader.
  final bool isArabic;

  static final DateTime _today = DateTime.utc(2026, 11, 17);
  static final Map<bool, List<String>> _months = <bool, List<String>>{
    false: <String>['August', 'September', 'October', 'November'],
    true: <String>['أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر'],
  };

  static const List<_Market> _all = <_Market>[
    _Market('SA', 'SAR', perDay: 9, worth: 412.35, others: <String>['KWD']),
    _Market('AE', 'AED', perDay: 5, worth: 268.9),
    _Market('KW', 'KWD', perDay: 3, worth: 21.375, decimals: 3),
    _Market('QA', 'QAR', perDay: 2, worth: 310),
    _Market('BH', 'BHD', perDay: 1, worth: 17.45, decimals: 3),
    _Market('OM', 'OMR', perDay: 0, worth: 0, decimals: 3, isOpen: false),
    _Market('EG', 'EGP', perDay: 6, worth: 2140.5),
    _Market('SY', 'SYP', perDay: 4, worth: 1284500, decimals: 0),
  ];

  Iterable<_Market> get _inView =>
      _all.where((_Market market) => only == null || market.code == only);

  DateTime _day(int place) => _today.subtract(Duration(days: days - 1 - place));

  String _short(DateTime day) =>
      '${day.day} ${_months[isArabic]![day.month - 8]}';

  static String _date(DateTime day) => day.toIso8601String().substring(0, 10);

  Map<String, Object?> _ordersOf(Iterable<_Market> markets) {
    List<int> line(int shift) => <int>[
          for (int day = 0; day < days; day++)
            markets.fold(0,
                (int sum, _Market market) => sum + market.ordersOf(day, shift))
        ];
    final List<int> now = line(0);
    final List<int> before = line(97);
    final int value = now.fold(0, (int sum, int count) => sum + count);
    final int valueBefore = before.fold(0, (int sum, int count) => sum + count);

    return <String, Object?>{
      'value': value,
      'before': valueBefore,
      'change': valueBefore == 0
          ? null
          : ((value - valueBefore) * 1000 / valueBefore).round() / 10,
      'series': now,
      'series_before': before,
    };
  }

  Map<String, Object?> get _window => <String, Object?>{
        'from': _date(_day(0)),
        'to': _date(_today),
        'days': days,
        'clamped': false,
        'timezone': 'Asia/Riyadh',
      };

  ServerAnswer get figures => _answer(<String, Object?>{
        'window': _window,
        'period': <String, Object?>{
          'type': 'custom_date',
          'bucket': 'day',
          'words': '${_short(_day(0))} – ${_short(_today)} 2026',
          'before': 'the days before',
          'marks': <String>[
            for (int day = 0; day < days; day++) _short(_day(day))
          ],
          'long_labels': <String>[
            for (int day = 0; day < days; day++) _short(_day(day))
          ],
        },
        'markets': <Object?>[
          for (final _Market market in _inView)
            <String, Object?>{
              'market': market.code,
              'storefront_currency': market.currency,
              'active': market.isOpen,
              'orders': _ordersOf(<_Market>[market]),
              'sales': market.salesOver(days),
            },
        ],
        'orders': _ordersOf(_inView),
      });

  /// The markets themselves, two of them added from the panel and therefore named by the server.
  ServerAnswer get markets {
    final Map<String, dynamic> data = contractData('markets');
    final List<dynamic> known = data['markets'] as List<dynamic>;

    return (
      status: 200,
      body: <String, Object?>{
        'data': <String, Object?>{
          ...data,
          'markets': <Object?>[
            ...known,
            for (final (String code, String currency, String name)
                in <(String, String, String)>[
              ('EG', 'EGP', isArabic ? 'مصر' : 'Egypt'),
              ('SY', 'SYP', isArabic ? 'سوريا' : 'Syria'),
            ])
              <String, Object?>{
                ...known.first as Map<String, dynamic>,
                'code': code,
                'path': code.toLowerCase(),
                'currency': currency,
                'name': name,
                'legal_entity': 'Lavkoo $name Trading Co.',
              },
          ],
        },
      }
    );
  }

  ServerAnswer get overview => _answer(<String, Object?>{
        'market': only ?? 'all',
        'window': _window,
        'markets': <Object?>[
          for (final _Market market in _inView) _cardOf(market),
        ],
        'unattributed': null,
      });

  Map<String, Object?> _cardOf(_Market market) {
    final Map<String, dynamic> card = Map<String, dynamic>.from(
        (contractData('overview_all')['markets'] as List<dynamic>).first
            as Map<String, dynamic>);
    final int orders = (_ordersOf(<_Market>[market])['value']! as int);
    final int waiting = market.perDay * 2;

    return <String, Object?>{
      ...card,
      'market': market.code,
      'storefront_currency': market.currency,
      'active': market.isOpen,
      'orders': <String, Object?>{
        'total': orders,
        'by_status': <String, int>{
          'pending': market.perDay,
          'confirmed': market.perDay ~/ 2,
          'processing': market.perDay ~/ 2,
          'out_for_delivery': market.perDay ~/ 3,
          'delivered': math.max(0, orders - waiting - market.perDay),
          'canceled': market.perDay ~/ 4,
        },
        'latest_at': orders == 0 ? null : '2026-11-17T05:40:00Z',
      },
      'sales': <String, Object?>{
        'by_currency': <Object?>[
          for (final Map<String, Object?> sale in market.salesOver(days))
            <String, Object?>{
              'currency': sale['currency'],
              'legal_entity_id': sale['legal_entity_id'],
              'legal_entity': sale['legal_entity'],
              'orders': sale['orders'],
              'gross': sale['plain'],
            },
        ],
        'unpriced': <String, Object?>{'orders': 0, 'reason': null},
        'combined': null,
        'reason': null,
      },
      'pending_fulfilment': <String, int>{'count': waiting},
      'returns': <String, int>{
        'refund_requests': market.perDay ~/ 2,
        'pending': market.perDay ~/ 4,
      },
      'stock': <String, Object?>{
        'zero': market.perDay ~/ 3 * 4,
        'low': market.perDay * 3,
        'oversold': 0,
        'oversold_units': 0,
        'reserved': null,
        'allocation': null,
      },
      'alerts': <String, int>{
        'critical': market.code == 'SA' ? 1 : 0,
        'warning': market.perDay ~/ 4,
        'info': market.isOpen ? 1 : 0,
      },
    };
  }

  static ServerAnswer _answer(Map<String, Object?> data) => (
        status: 200,
        body: <String, Object?>{
          'data': <String, Object?>{
            'scope': 'all',
            'market': 'all',
            'generated_at': '2026-11-17T06:00:00Z',
            'freshness': <String, Object?>{'mode': 'live', 'cached': false},
            ...data,
          },
        }
      );
}

class _Market {
  const _Market(this.code, this.currency,
      {required this.perDay,
      required this.worth,
      this.decimals = 2,
      this.others = const <String>[],
      this.isOpen = true});

  final String code;
  final String currency;
  final int perDay;
  final double worth;
  final int decimals;

  /// Currencies a few customers paid in besides its own.
  final List<String> others;
  final bool isOpen;

  int ordersOf(int day, int shift) {
    if (perDay == 0) return 0;
    final math.Random chance = math.Random(
        day * 31 + shift + code.codeUnitAt(0) * 7 + code.codeUnitAt(1));
    final double weekend = (day + shift) % 7 > 4 ? 1.5 : 1;
    return (perDay * weekend * (.45 + chance.nextDouble())).round();
  }

  String _text(double amount) {
    final List<String> parts = amount.toStringAsFixed(decimals).split('.');
    final String whole = parts.first.replaceAllMapped(
        RegExp(r'(?<=\d)(?=(\d{3})+$)'), (Match match) => ',');
    return parts.length == 1 ? whole : '$whole.${parts.last}';
  }

  List<Map<String, Object?>> salesOver(int days) {
    if (perDay == 0) return const <Map<String, Object?>>[];

    Map<String, Object?> sale(String currency, double worth, int every) {
      final List<int> orders = <int>[
        for (int day = 0; day < days; day++) ordersOf(day, 0) ~/ every
      ];
      final int count = orders.fold(0, (int sum, int of) => sum + of);
      final double value = count * worth;

      return <String, Object?>{
        'currency': currency,
        'legal_entity_id': 1,
        'legal_entity': 'Lavkoo $code Trading Co.',
        'orders': count,
        'decimals': decimals,
        'value': value,
        'series': <double>[for (final int of in orders) of * worth],
        'back': 0,
        'back_text': '${_text(0)}$currency',
        'text': '${_text(value)}$currency',
        'plain': value.toStringAsFixed(decimals),
        'change': perDay.isEven ? 12.4 : -6.8,
        'average_text': '${_text(worth)}$currency',
      };
    }

    return <Map<String, Object?>>[
      for (final String other in others) sale(other, worth / 12, 9),
      sale(currency, worth, 1),
    ];
  }
}
