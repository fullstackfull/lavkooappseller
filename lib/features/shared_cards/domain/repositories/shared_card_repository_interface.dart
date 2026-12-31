abstract class SharedCardRepositoryInterface {
  Future<dynamic> getOffers(int page);
  Future<dynamic> getRequests(int page);

  /// The products of the shop that stand alone, or, for one of them, the articles of others it may be.
  Future<dynamic> find(String words, {int? forProduct});
  Future<dynamic> ask(int productId, int withProductId);
  Future<dynamic> withdraw(int requestId);
  Future<dynamic> leave(int offerId);
}
