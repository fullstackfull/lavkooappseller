import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_facts.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/services/refund_service_interface.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_period_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// The requests for money of the shop's customers: the list, one of them in full, and the shop's answer.
class RefundController extends ChangeNotifier with TellsWhatWasNotRead {
  RefundController({required this.refundServiceInterface});

  final RefundServiceInterface refundServiceInterface;

  /// The page of one request says for itself that it could not be read.
  static const String oneRequest = 'one request';

  /// After "all", in the order they are chosen from.
  static const List<RefundStand> stands = <RefundStand>[
    RefundStand.waiting,
    RefundStand.approved,
    RefundStand.rejected,
    RefundStand.refunded,
  ];

  List<RefundModel>? _refundList;
  List<RefundModel>? get refundList => _refundList;

  RefundModel? _refundModel;
  RefundModel? get refundModel => _refundModel;

  RefundDetailsModel? _refundDetailsModel;
  RefundDetailsModel? get refundDetailsModel => _refundDetailsModel;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// 0 for all of them, and otherwise one more than the place in [stands].
  int _refundTypeIndex = 0;
  int get refundTypeIndex => _refundTypeIndex;

  RefundPeriod _period = RefundPeriod.all;
  RefundPeriod get period => _period;
  String? _from;
  String? _to;

  List<RefundModel> thoseThatStand(RefundStand stand) => <RefundModel>[
        for (final RefundModel refund in _refundList ?? const <RefundModel>[])
          if (refund.stand == stand) refund,
      ];

  List<RefundModel> get shownList => _refundTypeIndex == 0
      ? _refundList ?? const <RefundModel>[]
      : thoseThatStand(stands[_refundTypeIndex - 1]);

  void setIndex(int index) {
    _refundTypeIndex = index;
    notifyListeners();
  }

  Future<void> getRefundList(BuildContext context,
      {bool isReload = false,
      String type = 'all',
      String? startDate,
      String? endDate}) {
    _period = RefundPeriod.of(type);
    _from = startDate;
    _to = endDate;

    return readListAgain(isReload: isReload);
  }

  int _lastAsked = 0;

  /// The list of the days that are shown, as it stands now.
  Future<void> readListAgain({bool isReload = false}) async {
    readsAgain();
    if (isReload) {
      _refundList = null;
      notifyListeners();
    }

    final int asked = ++_lastAsked;
    final ApiResponse answer =
        await refundServiceInterface.getRefundList(_period.asked, _from, _to);
    // The answer to a question that another one has overtaken.
    if (asked != _lastAsked) return;
    if (answer.response?.statusCode == 200) {
      _refundList = <RefundModel>[
        for (final Map<String, dynamic> refund
            in (answer.response!.data as List<dynamic>)
                .cast<Map<String, dynamic>>())
          RefundModel.fromJson(refund),
      ];
    } else {
      wasNotRead(answer);
    }
    notifyListeners();
  }

  Future<void> getSingleRefundModel(BuildContext context, int? refundId) async {
    readsAgain(oneRequest);
    final ApiResponse answer =
        await refundServiceInterface.getSingleRefundModel(refundId);
    if (answer.response?.statusCode == 200) {
      final RefundModel request = RefundModel.fromJson(answer.response!.data);
      // A request that is no longer there is answered with an empty body, which would keep the page waiting for good.
      if (request.id == null) {
        wasNotRead(ApiResponse.withError('refund_was_not_found'), oneRequest);
      } else {
        _refundModel = request;
      }
    } else {
      wasNotRead(answer, oneRequest);
    }
    notifyListeners();
  }

  Future<void> getRefundReqInfo(BuildContext context, int? orderDetailId) =>
      _readRequest(orderDetailId);

  Future<void> _readRequest(int? orderDetailId) async {
    readsAgain(oneRequest);
    final ApiResponse answer =
        await refundServiceInterface.getRefundReqDetails(orderDetailId);
    if (answer.response?.statusCode == 200) {
      _refundDetailsModel = RefundDetailsModel.fromJson(answer.response!.data);
    } else {
      wasNotRead(answer, oneRequest);
    }
    notifyListeners();
  }

  void emptyRefundModel() => _refundModel = null;

  void emptyRefundDetailsModel() => _refundDetailsModel = null;

  /// Sends the shop's answer to a request. Answers nothing when the server took it, and otherwise why it did
  /// not. The list then stands at the answer that was given.
  Future<String?> updateRefundStatus(
      BuildContext context, int? id, String status, String note) async {
    _isLoading = true;
    notifyListeners();

    final ApiResponse answer =
        await refundServiceInterface.refundStatus(id, status, note);
    final String? refusal = _refusalOf(answer);
    if (refusal == null) {
      _refundTypeIndex = stands.indexOf(RefundStand.of(status)) + 1;
      _readWhatChanged();
    }

    _isLoading = false;
    notifyListeners();
    return refusal;
  }

  /// Sends the other one of an exchange. Answers nothing when it was sent, and otherwise why it was not.
  Future<String?> sendAnother(int? refundId) async =>
      _take(await refundServiceInterface.sendAnother(refundId));

  /// Says the shop's side of a request the platform looks at again.
  Future<String?> answerSecondLook(int? refundId, String message) async =>
      _take(await refundServiceInterface.answerSecondLook(refundId, message));

  String? _take(ApiResponse answer) {
    final String? refusal = _refusalOf(answer);
    if (refusal == null) _readWhatChanged();

    return refusal;
  }

  void _readWhatChanged() {
    final int? line =
        _refundDetailsModel?.refundRequest?.firstOrNull?.orderDetailsId;
    if (line != null) _readRequest(line);
    if (_refundList != null) readListAgain();
  }

  /// A field the server could not do with is answered with 200 and its complaint.
  static String? _refusalOf(ApiResponse answer) {
    if (answer.response?.statusCode != 200) return ApiChecker.reasonOf(answer);
    final Object? said = answer.response!.data;
    final Object? faults = said is Map ? said['errors'] : null;
    if (faults is! List || faults.isEmpty) return null;
    final Object? first = faults.first;

    return first is Map ? '${first['message']}' : '$first';
  }
}
