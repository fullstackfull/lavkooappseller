import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_api_client.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_token_store.dart';

/// The sign-in of a member on this phone. It tells its listeners when it is over; [whyOver] says why, and is empty when they
/// signed out themselves.
class MemberSession extends ChangeNotifier {
  MemberSession(
      {required MemberApiClient client, required MemberTokenStore store})
      : _client = client,
        _store = store;

  /// The one of the app; a widget that stands alone in a test has none.
  static MemberSession? get ofTheApp =>
      GetIt.instance.isRegistered<MemberSession>()
          ? GetIt.instance<MemberSession>()
          : null;

  final MemberApiClient _client;
  final MemberTokenStore _store;

  String? _token;
  String? _whyOver;

  bool get isOpen => _token != null;
  String? get whyOver => _whyOver;

  /// Finds the sign-in of an earlier start of the app.
  Future<bool> restore() async {
    final String? kept = await _store.read();
    _token ??= kept == null || kept.isEmpty ? null : kept;

    return isOpen;
  }

  Future<void> open(String token) async {
    _whyOver = null;
    _token = token;
    await _store.write(token);
  }

  /// Forgets the sign-in on this phone, then tells the server. A server that does not answer keeps nobody signed in here.
  Future<void> signOut() async {
    final String? token = _token;
    await _end();
    if (token != null) await _client.send('POST', 'sign-out', token: token);
  }

  /// Lets go of what is kept without a word, because somebody else signs in.
  Future<void> forget() async {
    _token = null;
    await _store.clear();
  }

  Future<MemberAnswer> ask(String path, {Map<String, Object?>? query}) =>
      _send('GET', path, query: query);

  Future<MemberAnswer> tell(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<MemberAnswer> takeAway(String path) => _send('DELETE', path);

  Future<MemberAnswer> _send(String method, String path,
      {Map<String, Object?>? query, Object? body}) async {
    final String? token = _token;
    if (token == null) {
      return const MemberAnswer.refused('member_sign_in_is_over', isOver: true);
    }

    final MemberAnswer answer = await _client.send(method, path,
        token: token, query: query, body: body);
    // A late refusal of an earlier sign-in says nothing about this one.
    if (answer.isOver && token == _token) await _end(why: answer.why);

    return answer;
  }

  Future<void> _end({String? why}) async {
    _token = null;
    _whyOver = why;
    notifyListeners();
    await _store.clear();
  }
}
