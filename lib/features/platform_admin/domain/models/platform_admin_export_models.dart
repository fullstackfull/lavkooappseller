import 'dart:convert';

import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// The second factor proved again on the session already in hand, for the one
/// route that asks for a recent proof rather than merely a valid token.
///
/// There is no new token and no new session: the proof is stamped on the
/// session's own row, so all this carries is how long it counts for.
class PlatformStepUp {
  /// The moment the proof stops counting, or null where there was nothing to
  /// prove -- see [reason].
  final DateTime? freshUntil;

  /// Why no code was read, when none was: the server says
  /// `second_factor_not_required`, which is the staging mode in which a password
  /// alone opens a full session. Null when a code was read.
  final String? reason;

  const PlatformStepUp({required this.freshUntil, required this.reason});

  static PlatformStepUp fromJson(Map<String, dynamic> json) => PlatformStepUp(
        freshUntil: PlatformJson.moment(json['fresh_until']),
        reason: PlatformJson.string(json['reason']),
      );
}

/// One market's orders of one window, as the file that left the platform.
///
/// The app holds the text and never the rows: what is in it is the server's to
/// decide, and this reads only the watermark the server wrote at the top of it,
/// so that the app can say what it is handing on.
class PlatformExportFile {
  /// The name the server gave it in `Content-Disposition`, or null where it gave
  /// none. A file is never named by the app from what it asked for: a name the
  /// app invents would say the window the app asked about and not the window the
  /// server exported.
  final String? name;

  /// The file, as it arrived. Nothing is parsed out of it and nothing is added.
  final String text;

  const PlatformExportFile({required this.name, required this.text});

  /// The watermark lines, which the server writes as comments so that a
  /// spreadsheet still reads the header row. They name the operator, the market,
  /// the window and the moment, so a file found on a laptop names the person who
  /// asked for it.
  List<String> get watermark => const LineSplitter()
      .convert(text)
      .takeWhile((String line) => line.startsWith('#'))
      .map((String line) => line.replaceFirst('#', '').trim())
      .where((String line) => line.isNotEmpty)
      .toList();

  /// How many rows of orders are in the file this app received: every line after
  /// the watermark and the header row.
  ///
  /// Counted here and never asked of the server, which does not answer it in a
  /// body it streams. A file with a watermark and a header and nothing else is
  /// zero, which is a market that sold nothing in the window and not a failure.
  int get rowCount {
    final List<String> lines = const LineSplitter()
        .convert(text)
        .where((String line) => line.trim().isNotEmpty)
        .toList();
    final int afterWatermark =
        lines.indexWhere((String line) => !line.startsWith('#'));
    if (afterWatermark < 0) return 0;

    // The first line that is not a comment is the header row.
    return lines.length - afterWatermark - 1;
  }

  /// How large the file is, in bytes of UTF-8, for the one sentence that says so
  /// before it is handed on.
  int get byteLength => utf8.encode(text).length;
}
