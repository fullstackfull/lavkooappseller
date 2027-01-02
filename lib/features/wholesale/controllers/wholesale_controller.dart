import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/models/wholesale_models.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/repositories/wholesale_repository_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// The groups of businesses, and what the shop's own goods cost the one that is open.
class WholesaleController with ChangeNotifier, TellsWhatWasNotRead {
  WholesaleController({required this.repository});

  final WholesaleRepositoryInterface repository;

  List<WholesaleGroup> groups = const <WholesaleGroup>[];
  List<WholesaleProduct> products = const <WholesaleProduct>[];
  WholesaleGroup? group;
  bool isLoading = true;
  bool isSending = false;
  int _page = 0;
  int _lastPage = 0;

  bool get hasMore => _page < _lastPage;

  /// Reads the groups, and the prices of the one that was open or of the first.
  Future<void> load() async {
    isLoading = true;
    readsAgain();
    notifyListeners();
    final ApiResponse answer = await repository.getGroups() as ApiResponse;
    if (answer.response?.statusCode != 200) {
      wasNotRead(answer);
      isLoading = false;
      notifyListeners();
      return;
    }
    groups = WholesaleGroup.listOf((answer.response!.data as Map)['groups']);
    group =
        groups.where((WholesaleGroup one) => one.id == group?.id).firstOrNull ??
            groups.firstOrNull;
    if (group == null) {
      products = const <WholesaleProduct>[];
      isLoading = false;
      notifyListeners();
      return;
    }
    await _read(1);
  }

  Future<void> open(WholesaleGroup one) {
    group = one;
    products = const <WholesaleProduct>[];

    return _read(1);
  }

  Future<void> more() => _read(_page + 1);

  Future<void> _read(int page) async {
    final int asked = group!.id;
    isLoading = true;
    readsAgain();
    notifyListeners();
    final ApiResponse answer =
        await repository.getProducts(asked, page: page) as ApiResponse;
    if (asked != group?.id) return;

    if (answer.response?.statusCode == 200) {
      final Map<dynamic, dynamic> told = answer.response!.data as Map;
      _page = page;
      _lastPage = int.tryParse('${told['last_page']}') ?? page;
      products = <WholesaleProduct>[
        if (page > 1) ...products,
        ...WholesaleProduct.listOf(told['products'])
      ];
    } else {
      wasNotRead(answer);
    }
    isLoading = false;
    notifyListeners();
  }

  /// The shop's goods that are meant by [words], and why they could not be read.
  Future<(List<WholesaleProduct>, String?)> find(String words) async {
    final ApiResponse answer = await repository.findGoods(words) as ApiResponse;
    if (answer.response?.statusCode != 200) {
      return (const <WholesaleProduct>[], ApiChecker.reasonOf(answer));
    }

    return (
      WholesaleProduct.listOf((answer.response!.data as Map)['goods']),
      null
    );
  }

  /// Writes a price for the open group. Gives back whether it was taken, and what the platform says of it.
  Future<(bool, String)> write(
          {required int product,
          required String variant,
          required int from,
          required double price}) =>
      _change(() => repository.write(group!.id,
          product: product, variant: variant, from: from, price: price));

  Future<(bool, String)> takeAway(WholesaleStep step) =>
      _change(() => repository.takeAway(group!.id, step.id));

  Future<(bool, String)> _change(Future<dynamic> Function() ask) async {
    isSending = true;
    notifyListeners();
    final ApiResponse answer = await ask() as ApiResponse;
    isSending = false;
    notifyListeners();
    if (answer.response?.statusCode != 200) {
      return (false, ApiChecker.reasonOf(answer));
    }
    await load();
    final Object? told = answer.response!.data;

    return (true, told is Map ? '${told['message'] ?? ''}' : '');
  }
}
