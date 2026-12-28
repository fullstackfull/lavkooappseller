import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/services/platform_offers_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';

/// What became of something the seller asked for: whether it is done, and the words of the server about it.
typedef OfferOutcome = ({bool isDone, String? words});

/// The platform's discounts that ask this shop to pay a part, held once for the whole app: the menu and the coupons ask it whether there
/// is anything to show, and the screens read and answer through it.
class PlatformOffersController extends ChangeNotifier {
  PlatformOffersController({required PlatformOffersServiceInterface service})
      : _service = service;

  static const int _decisionsOfAPage = 20;

  final PlatformOffersServiceInterface _service;

  /// Moves on with each sign-out, so an answer that arrives for the seller who left is dropped.
  int _reader = 0;

  PlatformOffersModel? _offers;
  PlatformOffersModel? get offers => _offers;

  String? _whyNotRead;

  /// Why the offers could not be read, for the page that shows them: the menu, which asks as well, says nothing about it.
  String? get whyNotRead => _whyNotRead;

  /// Hidden until the server says there is something to show; a server without these offers never does.
  bool get isOffered => _offers?.isOffered ?? false;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// The offer an answer is on its way for, and [theStandingAgreement] for what is agreed beforehand.
  String? _busyWith;
  String? get busyWith => _busyWith;
  static const String theStandingAgreement = 'standing';

  List<OfferDecisionModel>? _history;
  List<OfferDecisionModel>? get history => _history;
  int _decisionsInAll = 0;
  bool get hasOlderDecisions => (_history?.length ?? 0) < _decisionsInAll;
  bool _isHistoryLoading = false;
  bool get isHistoryLoading => _isHistoryLoading;
  String? _whyHistoryNotRead;
  String? get whyHistoryNotRead => _whyHistoryNotRead;

  PlatformOfferModel? offerOfCoupon(String? code) => _offers?.offers
      .where((PlatformOfferModel offer) => !offer.isASet && offer.code == code)
      .firstOrNull;

  /// Reads the offers without a word on failure: the menu asks for them too, where the seller asked for nothing.
  Future<void> load() async {
    final int reader = _reader;
    _isLoading = true;
    notifyListeners();

    final ApiResponse answer = await _service.getOffers();
    if (reader != _reader) return;

    final Map<String, dynamic>? body = _bodyOf(answer);
    if (body != null) _offers = PlatformOffersModel.fromJson(body);
    _whyNotRead = body == null ? _reasonOf(answer) : null;
    _isLoading = false;
    notifyListeners();
  }

  /// Agrees to pay the shop's part of [offer], or refuses to. An offer whose terms changed meanwhile is refused by the server, and then
  /// the offers are read again so the seller answers what stands now.
  Future<OfferOutcome> answer(PlatformOfferModel offer,
          {required bool isAgreed}) =>
      _act(offer.key,
          () => _service.answer(offerKey: offer.key, isAgreed: isAgreed),
          isReadAgain: true);

  Future<OfferOutcome> agreeBeforehand(
          {required double shopPercentUpTo,
          required double discountPercentUpTo,
          required DateTime until}) =>
      _act(
          theStandingAgreement,
          () => _service.agreeBeforehand(
              shopPercentUpTo: shopPercentUpTo,
              discountPercentUpTo: discountPercentUpTo,
              until: until));

  Future<OfferOutcome> endTheAgreement() =>
      _act(theStandingAgreement, _service.endTheAgreement);

  Future<void> loadHistory({bool isFromTheStart = true}) async {
    if (_isHistoryLoading) return;

    final int reader = _reader;
    final List<OfferDecisionModel> read = isFromTheStart
        ? const <OfferDecisionModel>[]
        : _history ?? const <OfferDecisionModel>[];
    _isHistoryLoading = true;
    notifyListeners();

    final ApiResponse answer = await _service.getHistory(
        offset: read.length ~/ _decisionsOfAPage + 1, limit: _decisionsOfAPage);
    if (reader != _reader) return;

    final Map<String, dynamic>? body = _bodyOf(answer);
    if (body != null) {
      final OfferHistoryModel page = OfferHistoryModel.fromJson(body);
      _history = <OfferDecisionModel>[...read, ...page.decisions];
      _decisionsInAll = page.totalSize;
    }
    _whyHistoryNotRead = body == null ? _reasonOf(answer) : null;
    _isHistoryLoading = false;
    notifyListeners();
  }

  /// Forgets everything of the shop that signs out.
  void forget() {
    _reader++;
    _offers = null;
    _whyNotRead = null;
    _history = null;
    _whyHistoryNotRead = null;
    _decisionsInAll = 0;
    _isLoading = false;
    _isHistoryLoading = false;
    _busyWith = null;
    notifyListeners();
  }

  /// [isReadAgain] for a request that does not answer with the offers as they stand after it.
  Future<OfferOutcome> _act(String what, Future<ApiResponse> Function() request,
      {bool isReadAgain = false}) async {
    if (_busyWith != null) return (isDone: false, words: null);

    final int reader = _reader;
    _busyWith = what;
    notifyListeners();

    final ApiResponse answer = await request();
    if (reader != _reader) return (isDone: false, words: null);

    final Map<String, dynamic>? body = _bodyOf(answer);
    if (isReadAgain) {
      await load();
      if (reader != _reader) return (isDone: false, words: null);
    } else if (body != null) {
      _offers = PlatformOffersModel.fromJson(body);
    }
    _busyWith = null;
    notifyListeners();

    if (body != null) return (isDone: true, words: body['message']?.toString());
    if (answer.error.toString() == 'unauthorized') {
      ApiChecker.checkApi(answer);
      return (isDone: false, words: null);
    }

    return (isDone: false, words: _reasonOf(answer));
  }

  /// In the words of the server where it gives any.
  String _reasonOf(ApiResponse answer) {
    final Object? refusal = answer.error;

    return refusal is String ? refusal : 'something_went_wrong';
  }

  Map<String, dynamic>? _bodyOf(ApiResponse answer) {
    final Object? body = answer.response?.data;

    return answer.response?.statusCode == 200 && body is Map
        ? Map<String, dynamic>.from(body)
        : null;
  }
}
