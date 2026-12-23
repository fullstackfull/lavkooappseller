/// Compares dotted version strings: 1 when [version1] is newer, -1 when it is
/// older, 0 when equal. It stands apart from `AppVersion` because
/// `tool/check_published_minimum.dart` asks the same question outside the app,
/// where nothing of Flutter can be loaded.
int compareVersions(String version1, String version2) {
  final List<String> a = version1.split('.');
  final List<String> b = version2.split('.');
  final int maxLength = a.length > b.length ? a.length : b.length;

  for (int i = 0; i < maxLength; i++) {
    final int p1 = i < a.length ? int.tryParse(a[i].trim()) ?? 0 : 0;
    final int p2 = i < b.length ? int.tryParse(b[i].trim()) ?? 0 : 0;
    if (p1 > p2) return 1;
    if (p1 < p2) return -1;
  }
  return 0;
}
