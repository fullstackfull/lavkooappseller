/// The markets a bank account or a document of the shop may be filed under, as the server offers them to whoever is asking.
///
/// A server that files such a row under no market sends nothing, and the forms then ask for nothing.
class MarketsOnOffer {
  const MarketsOnOffer({required this.countries, required this.mayServeEvery});

  /// What is sent, and shown as chosen, for a row that serves every market of the shop. The server tells it apart from a
  /// field that is not there, which leaves the row as it is.
  static const String everyMarket = '';

  final List<String> countries;
  final bool mayServeEvery;

  static MarketsOnOffer? fromJson(Map<String, dynamic> answer) {
    final Object? listed = answer['markets'];

    return listed is List
        ? MarketsOnOffer(
            countries: listed.map((Object? country) => '$country').toList(),
            mayServeEvery: answer['may_serve_every_market'] == true)
        : null;
  }

  /// Whether there is anything to choose. One market is no choice.
  bool get asksForOne => countries.length > 1;

  /// The choices of the form, in the order it lists them.
  List<String> get choices =>
      <String>[if (mayServeEvery) everyMarket, ...countries];

  /// What a new row is filed under before anybody chooses: every market for those who hold them all, their own for those
  /// who hold one, and null for those who hold several and have to say which.
  String? get firstChoice => mayServeEvery
      ? everyMarket
      : countries.length == 1
          ? countries.first
          : null;

  /// The choice that stands for a row filed under [country], or null when it is not theirs to choose.
  String? choiceOf(String? country) {
    final String choice = country ?? everyMarket;

    return choices.contains(choice) ? choice : null;
  }
}
