import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/services/return_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// The goods coming back.
///
/// Every action returns the reason it was refused rather than a bare false. A
/// return that cannot be received because it is already closed is a fact worth
/// telling the seller — "it didn't work" is not something anyone can act on.
class ReturnController with ChangeNotifier, TellsWhatWasNotRead {
  ReturnController({required this.returnServiceInterface});

  final ReturnServiceInterface returnServiceInterface;

  /// The page of one return says for itself that it could not be read.
  static const String oneReturn = 'one return';

  ReturnListModel? _list;
  ReturnListModel? get list => _list;

  /// The last page of the list that is held.
  int _page = 1;
  int get page => _page;

  ReturnShipmentModel? _current;
  ReturnShipmentModel? get current => _current;

  List<ReturnLedgerEntryModel> _ledger = const <ReturnLedgerEntryModel>[];
  List<ReturnLedgerEntryModel> get ledger => _ledger;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _status;
  String? get status => _status;

  List<ReturnShipmentModel> get returns =>
      _list?.returns ?? const <ReturnShipmentModel>[];
  List<String> get statuses => _list?.statuses ?? const <String>[];

  int _lastAsked = 0;

  /// The list from its first page on, or its next page behind what is held already.
  Future<void> getReturns(
      {String? status, bool clearStatus = false, int page = 1}) async {
    readsAgain();
    if (clearStatus) {
      _status = null;
    } else if (status != null) {
      _status = status;
    }

    _isLoading = page == 1;
    // Asked for by a page that is just being built.
    Future<void>.microtask(notifyListeners);

    final int asked = ++_lastAsked;
    final dynamic answer =
        await returnServiceInterface.getReturns(status: _status, offset: page);
    // The answer to a question that another one has overtaken.
    if (asked != _lastAsked) return;
    if (_isAMap(answer)) {
      final ReturnListModel read = ReturnListModel.fromJson(
          Map<String, dynamic>.from(answer.response!.data));
      _list = page == 1 ? read : _withThoseBefore(read);
      _page = page;
    } else if (answer is ApiResponse) {
      wasNotRead(answer);
    }

    _isLoading = false;
    notifyListeners();
  }

  ReturnListModel _withThoseBefore(ReturnListModel read) => ReturnListModel(
        totalSize: read.totalSize,
        statuses: read.statuses,
        returns: <ReturnShipmentModel>[...returns, ...read.returns],
      );

  Future<void> getReturn(int id) async {
    if (_current?.id != id) {
      _current = null;
      _ledger = const <ReturnLedgerEntryModel>[];
    }
    readsAgain(oneReturn);
    Future<void>.microtask(notifyListeners);

    final dynamic answer = await returnServiceInterface.getReturn(id);
    if (_isAMap(answer)) {
      final Map<String, dynamic> data =
          Map<String, dynamic>.from(answer.response!.data);
      _current = data['return'] is Map
          ? ReturnShipmentModel.fromJson(
              Map<String, dynamic>.from(data['return'] as Map))
          : null;
      _ledger = data['ledger'] is List
          ? (data['ledger'] as List)
              .whereType<Map>()
              .map((row) => ReturnLedgerEntryModel.fromJson(
                  Map<String, dynamic>.from(row)))
              .toList()
          : const <ReturnLedgerEntryModel>[];
    } else if (answer is ApiResponse) {
      wasNotRead(answer, oneReturn);
    }
    notifyListeners();
  }

  static bool _isAMap(dynamic answer) =>
      answer is ApiResponse &&
      answer.response?.statusCode == 200 &&
      answer.response?.data is Map;

  Future<String?> markInTransit(int id,
          {String? carrier, String? trackingNumber}) =>
      _act(
        id,
        () => returnServiceInterface.markInTransit(id,
            carrier: carrier, trackingNumber: trackingNumber),
      );

  Future<String?> receive(int id, {required bool restock}) => _act(
      id, () => returnServiceInterface.receive(id, restock: restock));

  Future<String?> reject(int id, {required String reason}) =>
      _act(id, () => returnServiceInterface.reject(id, reason: reason));

  /// Runs an action, and reads again what the pages show once the server has taken it.
  ///
  /// Returns null on success, or the refusal, which the sheet tells in place.
  Future<String?> _act(int id, Future<dynamic> Function() action) async {
    final dynamic answer = await action();
    if (answer is ApiResponse && answer.response?.statusCode != 200) {
      return ApiChecker.reasonOf(answer);
    }

    getReturn(id);
    getReturns();
    return null;
  }
}
