abstract class WholesaleRepositoryInterface {
  Future<dynamic> getGroups();
  Future<dynamic> getProducts(int group, {required int page});
  Future<dynamic> findGoods(String words);
  Future<dynamic> write(int group,
      {required int product,
      required String variant,
      required int from,
      required double price});
  Future<dynamic> takeAway(int group, int price);
}
