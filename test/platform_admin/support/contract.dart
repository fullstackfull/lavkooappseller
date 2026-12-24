import 'dart:convert';
import 'dart:io';

/// The answers the backend's own platform admin API renders, copied byte for
/// byte from `docs/gcc/platform-admin-fixtures/` of `fullstackfull/lavkoo`.
///
/// These are not transcriptions. `ContractFixturesTest` in that repository boots
/// the test application, asks every read of the API and writes what comes back,
/// and it fails on the next run if one byte of an answer changes. So a test here
/// that parses one of these parses what the server says, which is the thing
/// `fixtures.dart` says its own hand-written files are to be replaced by.
///
/// They are not formatted to this repository's conventions on purpose: they are
/// copies, and keeping them byte-identical is what lets the two repositories be
/// compared with `cmp` rather than with a parser that forgives a difference.
const String _directory = 'test/platform_admin/contract';

/// The whole file: the status the server answered and the body it sent.
Map<String, dynamic> contractAnswer(String name) =>
    jsonDecode(File('$_directory/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// The status of the answer, which a body alone cannot say.
int contractStatus(String name) => contractAnswer(name)['status'] as int;

/// The body of the answer, as the client receives it.
Map<String, dynamic> contractBody(String name) =>
    Map<String, dynamic>.from(contractAnswer(name)['body'] as Map);

/// What is inside `data` of a successful answer.
Map<String, dynamic> contractData(String name) =>
    Map<String, dynamic>.from(contractBody(name)['data'] as Map);

/// What a page answer says about itself, beside its rows.
Map<String, dynamic> contractMeta(String name) =>
    Map<String, dynamic>.from(contractBody(name)['meta'] as Map);

/// The rows inside `data` of an answer whose data is a list.
List<Map<String, dynamic>> contractRows(String name) =>
    (contractBody(name)['data'] as List)
        .map((Object? row) => Map<String, dynamic>.from(row! as Map))
        .toList();

/// Every answer in the directory, by name, sorted.
List<String> contractNames() => Directory(_directory)
    .listSync()
    .whereType<File>()
    .map((File file) => file.uri.pathSegments.last.replaceAll('.json', ''))
    .toList()
  ..sort();
