import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/domain/models/shared_offer.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/domain/repositories/shared_card_repository_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// The products of the shop that others sell too: where each stands, what was asked for, asking, taking it back and leaving.
class SharedCardController with ChangeNotifier, TellsWhatWasNotRead {
  SharedCardController({required this.repository});

  final SharedCardRepositoryInterface repository;

  List<SharedOffer> offers = const <SharedOffer>[];
  List<SharedRequest> requests = const <SharedRequest>[];

  /// What decides which offer stands first, once it can be bought.
  List<String> order = const <String>[];
  bool isOfRequests = false;
  bool isLoading = true;
  bool isSending = false;
  int _page = 0;
  int _total = 0;

  int get _held => isOfRequests ? requests.length : offers.length;
  bool get hasMore => _held < _total;

  Future<void> choose({required bool ofRequests}) {
    isOfRequests = ofRequests;
    _total = 0;
    offers = const <SharedOffer>[];
    requests = const <SharedRequest>[];

    return load();
  }

  Future<void> load() => _read(1);

  Future<void> more() => _read(_page + 1);

  Future<void> _read(int page) async {
    final bool ofRequests = isOfRequests;
    isLoading = true;
    readsAgain();
    notifyListeners();
    final ApiResponse answer = await (ofRequests
        ? repository.getRequests(page)
        : repository.getOffers(page)) as ApiResponse;
    if (ofRequests != isOfRequests) return;

    if (answer.response?.statusCode == 200) {
      final Map<dynamic, dynamic> told = answer.response!.data as Map;
      _page = page;
      _total = int.tryParse('${told['total_size']}') ?? 0;
      if (ofRequests) {
        requests = <SharedRequest>[
          if (page > 1) ...requests,
          for (final Map<dynamic, dynamic> one in _rows(told['requests']))
            SharedRequest.fromJson(one)
        ];
      } else {
        order = <String>[
          for (final Object? what
              in told['order'] as List? ?? const <dynamic>[])
            '$what'
        ];
        offers = <SharedOffer>[
          if (page > 1) ...offers,
          for (final Map<dynamic, dynamic> one in _rows(told['offers']))
            SharedOffer.fromJson(one)
        ];
      }
    } else {
      wasNotRead(answer);
    }
    isLoading = false;
    notifyListeners();
  }

  /// Null where the platform did not answer.
  Future<List<SharedProduct>?> find(String words, {int? forProduct}) async {
    final ApiResponse answer =
        await repository.find(words, forProduct: forProduct) as ApiResponse;
    if (answer.response?.statusCode != 200) return null;

    return <SharedProduct>[
      for (final Map<dynamic, dynamic> one
          in _rows((answer.response!.data as Map)['products']))
        if (SharedProduct.of(one) case final SharedProduct product) product
    ];
  }

  /// Each says why it was not done, or nothing once it was.
  Future<String?> ask(int productId, int withProductId) =>
      _sent(() => repository.ask(productId, withProductId));

  Future<String?> withdraw(SharedRequest request) =>
      _sent(() => repository.withdraw(request.id));

  Future<String?> leave(SharedOffer offer) =>
      _sent(() => repository.leave(offer.id));

  Future<String?> _sent(Future<dynamic> Function() send) async {
    isSending = true;
    notifyListeners();
    final ApiResponse answer = await send() as ApiResponse;
    isSending = false;
    notifyListeners();
    if (answer.response?.statusCode != 200) return ApiChecker.reasonOf(answer);
    await load();

    return null;
  }

  static Iterable<Map<dynamic, dynamic>> _rows(Object? told) => told is List
      ? told.whereType<Map<dynamic, dynamic>>()
      : const <Map<dynamic, dynamic>>[];
}
