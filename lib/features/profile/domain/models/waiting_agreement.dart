/// The words a shop sells under, as the owner of the shop is asked to agree to them.
class WaitingAgreement {
  const WaitingAgreement(
      {required this.version, required this.title, required this.words});

  /// Nothing for a server that does not ask.
  static WaitingAgreement? of(Object? answer) =>
      answer is Map && answer['version'] is String
          ? WaitingAgreement(
              version: answer['version'] as String,
              title: '${answer['title'] ?? ''}',
              words: '${answer['words'] ?? ''}')
          : null;

  final String version;
  final String title;
  final String words;
}
