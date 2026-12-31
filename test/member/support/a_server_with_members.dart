import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_api_client.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_token_store.dart';

typedef Asked = ({
  String method,
  String path,
  String? token,
  Map<String, dynamic> query,
  Object? body,
});

/// Answers the addresses a member may ask, as the server does, and keeps what was asked. An address nobody wrote an answer for
/// is refused, so that a question of the seller's app would be seen.
class AServerWithMembers implements HttpClientAdapter {
  AServerWithMembers({Map<String, Object?>? page}) {
    answers['GET page'] = (200, page ?? aPage());
    answers['POST sign-out'] = (200, <String, Object?>{'signed_out': true});
  }

  final Map<String, (int, Object?)> answers = <String, (int, Object?)>{};
  final List<Asked> asked = <Asked>[];

  /// The addresses, in the order they were asked.
  List<String> get addresses =>
      <String>[for (final Asked one in asked) '${one.method} ${one.path}'];

  Asked last(String address) =>
      asked.lastWhere((Asked one) => '${one.method} ${one.path}' == address);

  void refuse(String address, int status, {String? code, String? message}) =>
      answers[address] = (
        status,
        <String, Object?>{
          'errors': <Object?>[
            <String, Object?>{'code': code, 'message': message}
          ],
        }
      );

  /// Every address refuses the token, as they all do once a member was stopped.
  void refuseEverybody(String message) {
    for (final String address in answers.keys.toList()) {
      refuse(address, 401, code: 'member-signed-out', message: message);
    }
  }

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final String path = options.uri.path.replaceFirst('/api/v3/member/', '');
    asked.add((
      method: options.method,
      path: path,
      token: options.headers['Authorization'] as String?,
      query: options.uri.queryParameters,
      body: options.data,
    ));
    final (int, Object?) answer = answers['${options.method} $path'] ??
        (404, <String, Object?>{'message': 'No such address'});

    return ResponseBody.fromString(jsonEncode(answer.$2), answer.$1,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        });
  }

  @override
  void close({bool force = false}) {}
}

class AStoreInMemory implements MemberTokenStore {
  AStoreInMemory([this.kept]);

  String? kept;

  @override
  Future<String?> read() async => kept;

  @override
  Future<void> write(String token) async => kept = token;

  @override
  Future<void> clear() async => kept = null;
}

MemberSession sessionOver(AServerWithMembers server, AStoreInMemory store) =>
    MemberSession(
      client: MemberApiClient(
          baseUrl: 'https://shop.example.test', languageCode: () => 'ar')
        ..dio.httpClientAdapter = server,
      store: store,
    );

/// GET page, as the server answers it. The names are invented.
Map<String, Object?> aPage({
  String? state,
  List<String> written = const <String>[],
  String? reason,
  Map<String, bool> parts = const <String, bool>{},
  Map<String, Object?>? networks,
}) =>
    <String, Object?>{
      'page': <String, Object?>{
        'name': 'ليان الكرمي',
        'initial': 'ل',
        'headline': 'أجرّب منتجات العناية بالبشرة الجافة وأكتب عنها بصدق',
        'about': 'أكتب عن العناية بالبشرة منذ ست سنوات.',
        'type_name': 'صانعة محتوى',
        'avatar': 'https://shop.example.test/pictures/face.png',
        'cover': 'https://shop.example.test/pictures/cover.png',
        'is_verified': true,
        'address': 'https://shop.example.test/p/layan',
        'is_shown': true,
        'share': 'page-0',
        'standing': 'منشورة',
      },
      'changes': <String, Object?>{
        'state': state,
        'reason': reason,
        'sent_on': state == null || state == 'draft' ? null : '2026-12-28',
        'decided_on':
            state == 'approved' || state == 'sent_back' ? '2026-12-29' : null,
        'is_locked': state == 'waiting',
        'written': written,
      },
      'parts': <String, bool>{
        'words': true,
        'pictures': true,
        'look': true,
        'goods': true,
        'links': true,
        'new_links': true,
        'earnings': true,
        'advice': false,
        ...parts,
      },
      'languages': <Object?>[
        <String, Object?>{'code': 'sa', 'name': 'العربية', 'language': 'ar'},
        <String, Object?>{'code': 'en', 'name': 'English', 'language': 'en'},
      ],
      'words': <String, Object?>{
        'sa': <String, Object?>{
          'name': 'ليان الكرمي',
          'headline': 'أجرّب منتجات العناية بالبشرة الجافة وأكتب عنها بصدق',
          'about': 'أكتب عن العناية بالبشرة منذ ست سنوات.',
        },
        'en': <String, Object?>{
          'name': 'Layan Karmi',
          'headline': null,
          'about': null
        },
      },
      'name_is_needed': true,
      'pictures': <String, Object?>{
        'avatar': 'https://shop.example.test/pictures/face.png',
        'cover': 'https://shop.example.test/pictures/cover.png',
      },
      'picture_most_mb': 5,
      if (networks != null) 'networks': networks,
    };

/// The accounts of the member, as GET page answers them once the shop has them on.
Map<String, Object?> theNetworks({bool waits = true}) => <String, Object?>{
      'waits': waits,
      'fields': <Object?>[
        <String, Object?>{
          'network': 'instagram',
          'name': 'Instagram',
          'address': 'https://www.instagram.com/layan.k'
        },
        <String, Object?>{'network': 'x', 'name': 'X', 'address': null},
      ],
    };

/// What the shop allows beside a product, and a film that stands there already.
Map<String, Object?> theGoodsWithAFilm() {
  final Map<String, Object?> goods = theGoods();
  final List<Object?> lists = goods['lists']! as List<Object?>;
  final Map<String, Object?> routine = lists.first! as Map<String, Object?>;
  final List<Object?> products = routine['products']! as List<Object?>;
  (products.first! as Map<String, Object?>)['beside'] = <String, Object?>{
    'kind': 'film',
    'address': 'https://shop.example.test/films/1.mp4'
  };

  return <String, Object?>{
    ...goods,
    'beside': <String, Object?>{
      'may_be': <String>['picture', 'film', 'link', 'hologram'],
      'largest': 20480
    },
  };
}

Map<String, Object?> theGoods() => <String, Object?>{
      'kinds': <Object?>[
        <String, Object?>{'value': 'picks', 'name': 'منتجات أنصح بها'},
        <String, Object?>{'value': 'routine', 'name': 'روتين'},
        <String, Object?>{'value': 'set', 'name': 'مجموعة'},
      ],
      'most_in_a_list': 4,
      'lists': <Object?>[
        <String, Object?>{
          'id': 11,
          'share': 'list-11',
          'kind': 'routine',
          'heading': 'روتيني الصباحي للبشرة الجافة',
          'is_shown': true,
          'words': <String, Object?>{
            'sa': <String, Object?>{
              'title': 'روتيني الصباحي للبشرة الجافة',
              'intro': 'ثلاث خطوات قبل الخروج من البيت.',
            },
            'en': <String, Object?>{'title': null, 'intro': null},
          },
          'products': <Object?>[
            _product(501, 'غسول رغوي لطيف بخلاصة الشوفان', 'one',
                step: 'أولًا', says: 'لا يترك البشرة مشدودة'),
            _product(502, 'سيروم حمض الهيالورونيك 30 مل', 'two',
                step: 'ثانيًا'),
            _product(503, 'كريم مرطب بزبدة الشيا', 'three', step: 'ثالثًا'),
          ],
        },
        <String, Object?>{
          'id': -4,
          'kind': 'picks',
          'heading': 'منتجات أنصح بها',
          'is_shown': false,
          'words': <String, Object?>{
            'sa': <String, Object?>{'title': null, 'intro': null},
            'en': <String, Object?>{'title': null, 'intro': null},
          },
          'products': <Object?>[
            _product(504, 'واقي شمس خفيف بعامل حماية 50', 'four'),
          ],
        },
      ],
    };

Map<String, Object?> _product(int id, String name, String picture,
        {String? step, String? says}) =>
    <String, Object?>{
      'id': id,
      'name': name,
      'picture': 'https://shop.example.test/pictures/$picture.png',
      'says': says,
      'step': step,
      'share': id == 504 ? null : 'product-$id',
    };

Map<String, Object?> theLinks({bool isMadeByThem = true}) => <String, Object?>{
      'days': 30,
      'periods': <int>[30, 90, 365],
      'least': 5,
      'since': '2026-11-02',
      'orders': <String, Object?>{'is': 'counted', 'count': 38},
      'openings': <String, Object?>{'is': 'counted', 'count': 1246},
      'sales': <Object?>[
        <String, Object?>{'currency': 'SAR', 'amount': 6420.5},
        <String, Object?>{'currency': 'KWD', 'amount': 118.25},
      ],
      'links': <Object?>[
        <String, Object?>{
          'id': 1,
          'name': 'صفحتي',
          'address': 'https://shop.example.test/go/aw9znxs',
          'is_active': true,
          'made_on': '2026-11-02',
          'openings': <String, Object?>{'is': 'counted', 'count': 1102},
          'orders': <String, Object?>{'is': 'counted', 'count': 33},
        },
        <String, Object?>{
          'id': 2,
          'name': 'سيروم حمض الهيالورونيك 30 مل',
          'address': 'https://shop.example.test/go/k27mtqd',
          'is_active': true,
          'made_on': '2026-12-01',
          'openings': <String, Object?>{'is': 'counted', 'count': 144},
          'orders': <String, Object?>{'is': 'few', 'count': null},
        },
        <String, Object?>{
          'id': 3,
          'name': 'تخفيضات الخريف',
          'address': 'https://shop.example.test/go/z31ppab',
          'is_active': false,
          'made_on': '2026-11-05',
          'openings': <String, Object?>{'is': 'few', 'count': null},
          'orders': <String, Object?>{'is': 'kept', 'count': null},
        },
      ],
      'coupons': <Object?>[
        <String, Object?>{
          'code': 'LAYAN10',
          'valid_until': '2027-03-31',
          'orders': <String, Object?>{'is': 'counted', 'count': 12},
        },
      ],
      'choices': isMadeByThem
          ? <Object?>[
              <String, Object?>{
                'name': 'صفحتي',
                'pages': <Object?>[
                  <String, Object?>{'value': 'page-0', 'name': 'صفحتي'}
                ],
              },
              <String, Object?>{
                'name': 'منتج',
                'pages': <Object?>[
                  <String, Object?>{
                    'value': 'product-501',
                    'name': 'غسول رغوي لطيف بخلاصة الشوفان'
                  }
                ],
              },
            ]
          : <Object?>[],
    };

Map<String, Object?> theEarnings({bool isTrial = false, int page = 1}) =>
    <String, Object?>{
      'is_trial': isTrial,
      'sums': <Object?>[
        <String, Object?>{
          'currency': 'SAR',
          'expected': 642.05,
          'approved': isTrial ? null : 410.5,
          'paid': isTrial ? null : 300,
        },
        <String, Object?>{
          'currency': 'KWD',
          'expected': 11.825,
          'approved': isTrial ? null : 7.25,
          'paid': isTrial ? null : 0,
        },
      ],
      'page': page,
      'last_page': 2,
      'lines': <Object?>[
        <String, Object?>{
          'product': 'سيروم حمض الهيالورونيك 30 مل',
          'month': '2026-12',
          'amount': 18.5,
          'currency': 'SAR',
          'state': 'متوقعة',
          'is_approved': false,
          'is_lost': false,
        },
        <String, Object?>{
          'product': 'كريم مرطب بزبدة الشيا',
          'month': '2026-12',
          'amount': 1.375,
          'currency': 'KWD',
          'state': 'وافق عليها المتجر',
          'is_approved': true,
          'is_lost': false,
        },
        <String, Object?>{
          'product': 'غسول رغوي لطيف بخلاصة الشوفان',
          'month': '2026-11',
          'amount': 0,
          'currency': 'SAR',
          'state': 'أُعيد المنتج',
          'is_approved': false,
          'is_lost': true,
        },
      ],
      'payments': <Object?>[
        <String, Object?>{
          'reference': 'TR-2026-1184',
          'paid_on': '2026-12-05',
          'amount': '300.00',
          'currency': 'SAR',
        },
      ],
    };

/// GET advice: a set of two products, a page without words, a link without orders, and one this app does not know yet.
Map<String, Object?> theAdvice() => <String, Object?>{
      'days': 90,
      'findings': <Object?>[
        <String, Object?>{
          'kind': 'sets',
          'kind_name': 'مجموعات',
          'says': 'اجمع هذين المنتجين في مجموعة واحدة',
          'about': 'غسول رغوي لطيف + كريم مرطب',
          'why': 'اشتراهما العملاء معًا في الطلب نفسه.',
          'figures': <Object?>[
            <String, Object?>{'name': 'طلبات فيها المنتجان', 'value': '14'},
          ],
          'opens': 'goods',
          'button': 'ضعها في قائمة جديدة',
          'list_kind': 'set',
          'products': <Object?>[
            for (final (int id, String name, String picture)
                in <(int, String, String)>[
              (501, 'غسول رغوي لطيف بخلاصة الشوفان', 'one'),
              (503, 'كريم مرطب بزبدة الشيا', 'three'),
            ])
              <String, Object?>{
                'id': id,
                'name': name,
                'picture': 'https://shop.example.test/pictures/$picture.png',
              },
          ],
        },
        <String, Object?>{
          'kind': 'profile',
          'kind_name': 'صفحتك',
          'says': 'اكتب نبذة عنك',
          'about': '',
          'why': 'من يفتح صفحتك لا يجد فيها كلامًا منك.',
          'figures': <Object?>[
            <String, Object?>{'name': 'مرات فتح الصفحة', 'value': '1,246'},
          ],
          'opens': 'page',
          'button': 'افتح الصفحة لتعديلها',
          'list_kind': null,
          'products': <Object?>[],
        },
        <String, Object?>{
          'kind': 'falling',
          'kind_name': 'نتائج تتراجع',
          'says': 'الطلبات عن طريقك أقل من الشهر الماضي',
          'about': '',
          'why': 'أرسل رابطك مرة أخرى.',
          'figures': <Object?>[
            <String, Object?>{'name': 'هذا الشهر', 'value': 'أقل من 5'},
          ],
          'opens': 'links',
          'button': 'افتح الروابط',
          'list_kind': null,
          'products': <Object?>[],
        },
        <String, Object?>{
          'kind': 'later',
          'kind_name': 'جديد',
          'says': 'نصيحة من متجر أحدث',
          'about': null,
          'why': null,
          'figures': <Object?>[],
          'opens': 'somewhere',
          'button': 'افتح شيئًا آخر',
          'list_kind': null,
          'products': <Object?>[],
        },
      ],
    };
