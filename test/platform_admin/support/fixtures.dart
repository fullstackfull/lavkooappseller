import 'dart:convert';
import 'dart:io';

/// The bodies the real platform admin controllers answered, recorded verbatim.
///
/// They were captured by running the backend's own platform admin test world
/// (backend branch `wf/gcc20-platform`) against the real controllers and saving
/// every answer byte for byte, so these tests parse what the server says and
/// not a transcription of what its documentation says. The only change made to
/// them is the sign-in token, which is replaced by an obviously fake one.
///
/// The fixtures marked with a `source` in `index.json` are the exception: they were
/// written by hand from the contract, `docs/gcc/GCC-20-PLATFORM-ADMIN-API.md` of the
/// backend, delivery 2 (the second factor, the capabilities, ending the other
/// sessions, the new audit actions), because the backend's test world was not run
/// again to record them. A test that parses one of those proves that the app reads
/// the contract, not that the server says it. They are to be replaced by recordings.
///
/// Since 2026-12-19 there IS a reproducible set beside them: `contract/`, loaded by
/// `support/contract.dart`, copied byte for byte out of the backend's own
/// `docs/gcc/platform-admin-fixtures/`, which its `ContractFixturesTest` renders by
/// asking the running API and compares on every backend run. Branch `wf/gcc20-platform`
/// named above no longer exists and nothing reproduces the recordings here, so where
/// the two sets disagree about one endpoint, the rendered one is the server and these
/// are not. The first disagreement found was `markets_owner.json`, which gave all six
/// markets one company name: the server answers the company of each market's own
/// country, and had done for three weeks of green runs here.
///
/// `index.json` holds what the body alone cannot say: the status, the
/// `Retry-After` header of a throttled answer, and the `Content-Disposition`
/// file name of the one answer that is a file.
const String _directory = 'test/platform_admin/fixtures';

/// What a fixture's file is written as, from the index's `body`. Every recorded
/// body is `json`; the export answers a CSV, and that is kept as the `csv` file
/// the server would have sent rather than as a JSON string of it, so that what
/// a test reads is what a spreadsheet would read.
String fixtureExtension(String name) => _index()[name]?['body'] as String? ?? 'json';

String rawFixture(String name) => File('$_directory/$name.${fixtureExtension(name)}').readAsStringSync();

Map<String, dynamic> fixture(String name) {
  assert(fixtureExtension(name) == 'json', '$name is not a JSON fixture: it is ${fixtureExtension(name)}');

  return jsonDecode(rawFixture(name)) as Map<String, dynamic>;
}

/// What is inside `data` of a successful answer.
Map<String, dynamic> fixtureData(String name) => Map<String, dynamic>.from(fixture(name)['data'] as Map);

/// The rows of `data` of a successful list answer.
List<Map<String, dynamic>> fixtureRows(String name) =>
    (fixture(name)['data'] as List).map((row) => Map<String, dynamic>.from(row as Map)).toList();

/// What a list answer says about itself.
Map<String, dynamic> fixtureMeta(String name) => Map<String, dynamic>.from(fixture(name)['meta'] as Map);

int fixtureStatus(String name) => _index()[name]!['status'] as int;

String? fixtureRetryAfter(String name) => _index()[name]!['retry_after'] as String?;

/// Where a fixture that was not recorded comes from, or null for one that was.
String? fixtureSource(String name) => _index()[name]!['source'] as String?;

/// The name the server put in `Content-Disposition`, for a fixture that is a
/// file. Null for every answer that is a body.
String? fixtureFileName(String name) => _index()[name]!['filename'] as String?;

/// Every fixture there is, as the index names them.
List<String> fixtureNames() => _index().keys.toList();

/// Every fixture file on disk, by the name the index would know it by. A file
/// that the index does not name is invisible to every census over the fixtures,
/// which is what this is here to make impossible.
List<String> fixtureFilesOnDisk() => Directory(_directory)
    .listSync()
    .whereType<File>()
    .map((File file) => file.uri.pathSegments.last)
    .where((String name) => name != 'index.json')
    .map((String name) => name.substring(0, name.lastIndexOf('.')))
    .toList()
  ..sort();

Map<String, dynamic> _index() {
  final Map<String, dynamic> decoded =
      jsonDecode(File('$_directory/index.json').readAsStringSync()) as Map<String, dynamic>;
  return decoded.map((String name, Object? entry) => MapEntry(name, Map<String, dynamic>.from(entry as Map)));
}

/// The sign-in token the fixtures carry, to look for in places it must never be.
const String fixtureToken = 'lkpa_TESTTOKEN0123456789TESTTOKEN0123456789TESTTOKEN0123456789TESTTOK';

/// The challenge of the second step the fixtures carry, to look for in places it must never be.
const String fixtureChallenge = 'lkpc_TESTCHALLENGE0123456789TESTCHALLENGE0123456789AB';
