import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_advice.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_changes_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_figures.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_look.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';

/// The parts of the app of a member that are read for themselves.
enum MemberPart {
  page('page'),
  changes('page/changes'),
  look('look'),
  goods('goods'),
  links('links'),
  earnings('earnings'),
  advice('advice');

  const MemberPart(this.path);

  final String path;
}

/// A picture chosen for the page, or the wish to have none there.
class OwnPictureChoice {
  const OwnPictureChoice.file(String this.path);

  const OwnPictureChoice.none() : path = null;

  final String? path;
}

/// What a member sees and does. The server decides what may be done and when customers see it; nothing here does.
class MemberController extends ChangeNotifier {
  MemberController(this._session);

  final MemberSession _session;

  OwnPage? _page;
  OwnChangesBeside? _beside;
  List<OwnLookSetting>? _look;
  OwnGoods? _goods;
  OwnLinks? _links;
  OwnEarnings? _earnings;
  OwnAdvice? _advice;
  bool _isBusy = false;
  bool _isReadingMore = false;
  bool _isGone = false;
  final Map<MemberPart, String> _whyNot = <MemberPart, String>{};
  final Map<MemberPart, int> _asked = <MemberPart, int>{};

  OwnPage? get page => _page;
  OwnChangesBeside? get beside => _beside;
  List<OwnLookSetting>? get look => _look;
  OwnGoods? get goods => _goods;
  OwnLinks? get links => _links;
  OwnEarnings? get earnings => _earnings;
  OwnAdvice? get advice => _advice;

  /// Something is on its way to the server.
  bool get isBusy => _isBusy;
  bool get isReadingMore => _isReadingMore;

  /// While the shop is deciding nothing may be written.
  bool get isLocked => _page?.changes.isLocked ?? false;

  /// Why a part could not be read: an answer that never came is no empty list.
  String? whyNotRead(MemberPart part) => _whyNot[part];

  Future<void> readPage() => _read(MemberPart.page,
      (Map<String, dynamic> body) => _page = OwnPage.fromJson(body));

  Future<void> readChanges() => _read(MemberPart.changes,
      (Map<String, dynamic> body) => _beside = OwnChangesBeside.fromJson(body));

  Future<void> readLook() => _read(MemberPart.look,
      (Map<String, dynamic> body) => _look = OwnLookSetting.listFromJson(body));

  Future<void> readGoods() => _read(MemberPart.goods,
      (Map<String, dynamic> body) => _goods = OwnGoods.fromJson(body));

  Future<void> readLinks({int? days}) => _read(MemberPart.links,
      (Map<String, dynamic> body) => _links = OwnLinks.fromJson(body),
      query: <String, Object?>{'days': days ?? _links?.days ?? 30});

  Future<void> readEarnings() => _read(MemberPart.earnings,
      (Map<String, dynamic> body) => _earnings = OwnEarnings.fromJson(body));

  Future<void> readAdvice() => _read(MemberPart.advice,
      (Map<String, dynamic> body) => _advice = OwnAdvice.fromJson(body));

  Future<void> readMoreEarnings() async {
    final OwnEarnings? read = _earnings;
    if (read == null || _isReadingMore || read.page >= read.lastPage) return;
    _isReadingMore = true;
    _tell();
    await _read(
        MemberPart.earnings,
        (Map<String, dynamic> body) =>
            _earnings = OwnEarnings.fromJson(body, before: read.lines),
        query: <String, Object?>{'page': read.page + 1});
    _isReadingMore = false;
    _tell();
  }

  /// Everything that was read is read again: another language, or a pull at the page.
  Future<void> readAgain() => Future.wait(<Future<void>>[
        readPage(),
        if (_goods != null) readGoods(),
        if (_links != null) readLinks(),
        if (_earnings != null) readEarnings(),
        if (_advice != null) readAdvice(),
      ]);

  /// The words with the pictures, in one: that is how the page of the website sends them too.
  Future<MemberAnswer> savePage(
      {Map<String, Map<String, String>>? words,
      Map<String, OwnPictureChoice> pictures =
          const <String, OwnPictureChoice>{}}) async {
    final FormData form = FormData();
    words?.forEach((String language, Map<String, String> said) => said.forEach(
        (String field, String text) => form.fields
            .add(MapEntry<String, String>('words[$language][$field]', text))));
    for (final MapEntry<String, OwnPictureChoice> chosen in pictures.entries) {
      if (chosen.value.path case final String path) {
        form.files.add(MapEntry<String, MultipartFile>(
            chosen.key, await MultipartFile.fromFile(path)));
      } else {
        form.fields.add(MapEntry<String, String>('without_${chosen.key}', '1'));
      }
    }

    return _write(() => _session.tell('page', body: form));
  }

  Future<MemberAnswer> sendToTheShop() =>
      _write(() => _session.tell('page/send'));

  Future<MemberAnswer> takeBack() =>
      _write(() => _session.tell('page/take-back'));

  Future<MemberAnswer> throwAway() async {
    final MemberAnswer answer =
        await _write(() => _session.tell('page/throw-away'));
    if (answer.isTaken && _goods != null) await readGoods();

    return answer;
  }

  Future<MemberAnswer> saveLook(Map<String, String?> settings) => _write(() =>
      _session.tell('look', body: <String, Object?>{'settings': settings}));

  Future<MemberAnswer> saveNetworks(Map<String, String> written) => _write(() =>
      _session.tell('networks', body: <String, Object?>{'networks': written}));

  Future<MemberAnswer> saveList(OwnList list) async {
    final Map<int, String> files = list.files;
    final Object body =
        files.isEmpty ? list.toJson() : await _formOf(list, files);

    return _write(
        () => _session.tell(
            <Object>['goods', if (list.id != null) list.id!].join('/'),
            body: body),
        keep: _keepGoods);
  }

  /// A list with files goes as a form, in which a switch is a 1 or a 0.
  static Future<FormData> _formOf(OwnList list, Map<int, String> files) async {
    final FormData form = FormData();
    void write(String name, Object? value) {
      switch (value) {
        case final Map<String, Object?> named:
          named.forEach((String key, Object? one) => write('$name[$key]', one));
        case final List<Object?> several:
          for (final (int at, Object? one) in several.indexed) {
            write('$name[$at]', one);
          }
        case final bool isOn:
          form.fields.add(MapEntry<String, String>(name, isOn ? '1' : '0'));
        default:
          form.fields.add(MapEntry<String, String>(name, '${value ?? ''}'));
      }
    }

    list.toJson().forEach(write);
    for (final MapEntry<int, String> file in files.entries) {
      form.files.add(MapEntry<String, MultipartFile>(
          'products[${file.key}][beside]',
          await MultipartFile.fromFile(file.value)));
    }

    return form;
  }

  Future<MemberAnswer> removeList(int list) =>
      _write(() => _session.takeAway('goods/$list'), keep: _keepGoods);

  Future<MemberAnswer> makeLink(String opens) => _write(
          () => _session.tell('links', body: <String, Object?>{
                'opens': opens,
                'days': _links?.days ?? 30,
              }), keep: (Map<String, dynamic> body) {
        if (body['links'] is List) _links = OwnLinks.fromJson(body);
      });

  /// The address of the page as it would be, for an hour.
  Future<MemberAnswer> addressToLookAt() => _session.ask('page/preview');

  /// What is sent to somebody who should see one of the own pages.
  Future<MemberAnswer> addressToSend(String page) => _write(
      () => _session.tell('share', body: <String, Object?>{'opens': page}));

  Future<List<OwnProduct>?> find(String word) async {
    final MemberAnswer answer =
        await _session.ask('goods/find', query: <String, Object?>{'q': word});

    return answer.isTaken
        ? <OwnProduct>[
            for (final Object? product in listOf(answer.body['goods']))
              OwnProduct.fromJson(mapOf(product))
          ]
        : null;
  }

  Future<void> signOut() => _session.signOut();

  void _keepGoods(Map<String, dynamic> body) {
    if (body['lists'] is List) _goods = OwnGoods.fromJson(body);
  }

  Future<void> _read(
      MemberPart part, void Function(Map<String, dynamic> body) keep,
      {Map<String, Object?>? query}) async {
    final int turn = _asked[part] = (_asked[part] ?? 0) + 1;
    if (_whyNot.remove(part) != null) _tell();
    final MemberAnswer answer = await _session.ask(part.path, query: query);
    // An answer that was overtaken by a later question is not kept.
    if (_isGone || turn != _asked[part]) return;
    answer.isTaken ? keep(answer.body) : _whyNot[part] = answer.why!;
    _tell();
  }

  Future<MemberAnswer> _write(Future<MemberAnswer> Function() act,
      {void Function(Map<String, dynamic> body)? keep}) async {
    if (_isBusy) return const MemberAnswer.refused('member_one_moment');
    _isBusy = true;
    _tell();
    final MemberAnswer answer = await act();
    _isBusy = false;
    if (_isGone) return answer;
    if (answer.isTaken) {
      final Map<String, dynamic> state = mapOf(answer.body['state']);
      if (state['page'] is Map) {
        // What an older question still brings is older than this.
        _asked[MemberPart.page] = (_asked[MemberPart.page] ?? 0) + 1;
        _page = OwnPage.fromJson(state);
      }
      keep?.call(answer.body);
    }
    _tell();

    return answer;
  }

  void _tell() {
    if (!_isGone) notifyListeners();
  }

  @override
  void dispose() {
    _isGone = true;
    super.dispose();
  }
}
