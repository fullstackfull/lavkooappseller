import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

/// Somebody who opens every page of the app and touches everything on it once, and writes down what each touch did: the requests it caused and
/// what the server answered, the page it led to, what the app said, what was thrown. A place that can be touched is known by the line of the
/// app that made it, so what was never touched can be read off the source.
class AnExplorer {
  AnExplorer(this.tester, this.out, {required this.round, required this.words});

  final WidgetTester tester;
  final Directory out;
  final String round;

  /// Every word of the app in the language it is in: a label of a button, against the name of a product.
  final Set<String> words;

  /// The classes of the inventory's screens; a page is told by those that are drawn.
  static final Set<String> screens =
      File('test/served_world/screens.txt').readAsLinesSync().toSet();

  final Set<String> _touched = <String>{};
  final Map<String, int> _touchedOfALine = <String, int>{};
  final Set<String> _photographed = <String>{};
  final List<Map<String, Object?>> asked = <Map<String, Object?>>[];

  /// Every question of the round that was answered with a yes, for a proof that names the question it rests on.
  final Set<String> answered = <String>{};
  final List<String> thrown = <String>[];
  final Set<String> _answered = <String>{};

  /// What the server answered to each question asked with GET, for [standing].
  final Map<String, Object?> answers = <String, Object?>{};
  int _underWay = 0;

  /// `on`, `off`, or `500`: what the app meets when it asks its server.
  String network = 'on';
  int photographs = 0;

  void write(Map<String, Object?> fact) => File('${out.path}/$round.jsonl')
      .writeAsStringSync('${jsonEncode(fact)}\n',
          mode: FileMode.append, flush: true);

  /// Hears what the app sends without its own client: the forms with files.
  http.Client listeningClient() => _Heard(this);

  void listenTo(Dio dio) {
    final Map<RequestOptions, Stopwatch> began = <RequestOptions, Stopwatch>{};
    void note(RequestOptions request, int? status, Object? said) {
      _underWay--;
      final Uri uri = request.uri;
      if ('$status'.startsWith('2')) answered.add(uri.path);
      final Object? body = request.data;
      asked.add(<String, Object?>{
        'method': request.method,
        'path': uri.path,
        if (uri.query.isNotEmpty)
          'query':
              uri.query.length > 200 ? uri.query.substring(0, 200) : uri.query,
        if (body != null)
          'sent': _short(
              body is FormData
                  ? '${body.fields} files ${body.files.map((MapEntry<String, MultipartFile> file) => file.key).toList()}'
                  : body,
              400),
        'status': status,
        'ms': began.remove(request)?.elapsedMilliseconds,
        if (status == null || status >= 400) 'said': _short(said, 300),
      });
      if (request.method == 'GET' && status == 200) {
        answers[uri.path] = said;
      }
      _keep(said);
    }

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (RequestOptions request, RequestInterceptorHandler handler) {
        _underWay++;
        began[request] = Stopwatch()..start();
        switch (network) {
          case 'off':
            handler.reject(
                DioException.connectionError(
                    requestOptions: request,
                    reason: 'the network was taken away'),
                true);
          case '500':
            handler.reject(
                DioException.badResponse(
                    statusCode: 500,
                    requestOptions: request,
                    response: Response<dynamic>(
                        requestOptions: request,
                        statusCode: 500,
                        data: <String, Object?>{'message': 'Server Error'})),
                true);
          case 'slow':
            Timer(const Duration(seconds: 14), () => handler.next(request));
          default:
            handler.next(request);
        }
      },
      onResponse:
          (Response<dynamic> answer, ResponseInterceptorHandler handler) {
        note(answer.requestOptions, answer.statusCode, answer.data);
        handler.next(answer);
      },
      onError: (DioException error, ErrorInterceptorHandler handler) {
        note(error.requestOptions, error.response?.statusCode,
            error.response?.data ?? '${error.type}');
        handler.next(error);
      },
    ));
  }

  static String _short(Object? what, int most) {
    final String text = what is String
        ? what
        : what is Map || what is List
            ? _json(what!)
            : '$what';
    return text.length > most ? text.substring(0, most) : text;
  }

  static String _json(Object what) {
    try {
      return jsonEncode(what);
    } catch (_) {
      return '$what';
    }
  }

  void _keep(Object? said) {
    if (said is Map) {
      said.values.forEach(_keep);
    } else if (said is List) {
      said.forEach(_keep);
    } else if (said is String && said.trim().length > 3 ||
        said is num && said.abs() > 9) {
      _answered.add('$said'.trim());
    }
  }

  void takeTheErrors() {
    FlutterError.onError = (FlutterErrorDetails details) {
      final String what = details.exceptionAsString().split('\n').first;
      final Match? at = RegExp(
              r'package:syriacosmeticsmanger/([\w/]+\.dart[: ]\d+)|(?<=/)lib/([\w/]+\.dart:\d+)')
          .firstMatch('${details.toString()} ${details.stack}');
      if (!what.contains('<SnackBar Hero tag')) {
        thrown.add(
            '${_short(what, 220)} @ ${at?.group(1) ?? at?.group(2) ?? '?'}');
      }
    };
  }

  Future<void> pump([int milliseconds = 100]) async {
    for (int past = 0; past < milliseconds; past += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      final Object? one = tester.takeException();
      if (one != null && !'$one'.contains('<SnackBar Hero tag')) {
        thrown.add(_short('$one'.split('\n').first, 250));
      }
    }
  }

  /// Until every question has its answer and none has led to another.
  Future<void> settle({int most = 12000}) async {
    final Stopwatch watch = Stopwatch()..start();
    int quiet = 0;
    while (quiet < 400 && watch.elapsedMilliseconds < most) {
      await pump();
      quiet = _underWay == 0 ? quiet + 100 : 0;
    }
  }

  Iterable<Element> get _all sync* {
    final List<Element> open = <Element>[tester.binding.rootElement!];
    while (open.isNotEmpty) {
      final Element at = open.removeLast();
      yield at;
      final List<Element> below = <Element>[];
      at.debugVisitOnstageChildren(below.add);
      open.addAll(below.reversed);
    }
  }

  /// The pages drawn now, the lowest first.
  List<String> get here => <String>{
        for (final Element element in _all)
          if (screens.contains('${element.widget.runtimeType}'))
            '${element.widget.runtimeType}',
      }.toList();

  List<String> get written => <String>[
        for (final Element element in _all)
          if (element.widget is RichText && _isSeen(element))
            (element.widget as RichText)
                .text
                .toPlainText(includePlaceholders: false)
                .trim()
          else if (element.widget is EditableText)
            (element.widget as EditableText).controller.text.trim(),
      ].where((String text) => text.isNotEmpty).toList();

  bool _isSeen(Element element) {
    final RenderObject? drawn = element.findRenderObject();
    return drawn is RenderBox &&
        drawn.attached &&
        drawn.hasSize &&
        drawn.size.width > 0;
  }

  /// The page as a whole: what is drawn and what lies over it.
  String get _stand => '${here.join('>')} #$_routes';

  int get _routes {
    int routes = 0;
    void count(Element at) {
      if ('${at.widget.runtimeType}' == '_ModalScopeStatus') {
        routes++;
      }
      at.visitChildren(count);
    }

    count(tester.binding.rootElement!);
    return routes;
  }

  Future<String> photograph(String name) async {
    final RenderView view = tester.binding.renderViews.first;
    final OffsetLayer layer = view.debugLayer! as OffsetLayer;
    final ui.Image picture =
        await layer.toImage(Offset.zero & view.size, pixelRatio: 0.8);
    final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    final String file =
        '$round-${'${++photographs}'.padLeft(3, '0')}-${_fileName(name)}.png';
    File('${out.path}/$file').writeAsBytesSync(bytes!.buffer.asUint8List());
    return file;
  }

  /// The line of the app that made what [element] belongs to.
  String _lineOf(Element element) {
    String? line;
    bool look(Element at) {
      final Object? place = at.widget.toDiagnosticsNode().toJsonMap(
          InspectorSerializationDelegate(
              service: WidgetInspectorService.instance))['creationLocation'];
      if (place is Map &&
          '${place['file']}'.contains('/lib/') &&
          !'${place['file']}'.contains('.pub-cache') &&
          !'${place['file']}'.contains('/flutter/packages/')) {
        line = '${'${place['file']}'.split('/lib/').last}:${place['line']}';
        return false;
      }
      return true;
    }

    if (look(element)) {
      int far = 0;
      element.visitAncestorElements((Element at) => ++far < 60 && look(at));
    }
    return line ?? '?';
  }

  String _labelOf(Element element) {
    final List<String> said = <String>[];
    void read(Element at) {
      final Widget widget = at.widget;
      if (widget is RichText) {
        final String text =
            widget.text.toPlainText(includePlaceholders: false).trim();
        if (text.isNotEmpty && text.runes.first < 0xE000) {
          said.add(text);
        } else if (text.isNotEmpty) {
          said.add('icon ${text.runes.first.toRadixString(16)}');
        }
      } else if (widget is Image && widget.image is AssetImage) {
        said.add((widget.image as AssetImage).assetName.split('/').last);
      }
      at.visitChildren(read);
    }

    read(element);
    return _short(said.join(' / '), 90);
  }

  /// What can be touched on the page that lies on top, each with its line and its label.
  List<({Element element, String line, String label, String kind})>
      get touchable {
    final List<({Element element, String line, String label, String kind})>
        found = <({Element element, String line, String label, String kind})>[];
    final Size size = tester.view.physicalSize / tester.view.devicePixelRatio;
    for (final Element element in _all) {
      final Widget widget = element.widget;
      final bool isTouched = widget is GestureDetector &&
              (widget.onTap != null ||
                  widget.onTapUp != null ||
                  widget.onTapDown != null && widget.onTapCancel != null) ||
          widget is InkResponse && widget.onTap != null;
      if (!isTouched ||
          !_isSeen(element) ||
          widget is GestureDetector && _isInside<InkResponse>(element)) {
        continue;
      }
      if (_isInside<EditableText>(element) || _isInside<SnackBar>(element)) {
        continue;
      }
      final ModalRoute<Object?>? route = ModalRoute.of(element);
      if (route != null && !route.isCurrent) {
        continue;
      }
      final Offset at =
          (element.findRenderObject()! as RenderBox).localToGlobal(Offset.zero);
      if (at.dx > size.width || at.dx < -size.width) {
        continue;
      }
      found.add((
        element: element,
        line: _lineOf(element),
        label: _labelOf(element),
        kind: _kindOf(element)
      ));
    }
    return found;
  }

  static String _kindOf(Element element) {
    String kind = 'tap';
    int far = 0;
    element.visitAncestorElements((Element at) {
      final String name = '${at.widget.runtimeType}'.split('<').first;
      if (const <String>{
        'Switch',
        'FlutterSwitch',
        'CupertinoSwitch',
        'Checkbox',
        'Radio',
        'TabBar',
        'DropdownButton',
        'PopupMenuButton',
        'IconButton',
        'ElevatedButton',
        'TextButton',
        'OutlinedButton',
        'FloatingActionButton',
        'BackButton',
        'ChoiceChip',
        'FilterChip',
        'ListTile'
      }.contains(name)) {
        kind = name;
        return false;
      }
      return ++far < 14;
    });
    return kind;
  }

  static bool _isInside<T extends Widget>(Element element) {
    bool isIt = false;
    int far = 0;
    element.visitAncestorElements((Element at) {
      isIt = at.widget is T;
      return !isIt && ++far < 12;
    });
    return isIt;
  }

  Future<Map<String, Object?>> touch(
      ({Element element, String line, String label, String kind}) one,
      {String? place}) async {
    final List<String> before = written;
    final String from = _stand;
    final int askedBefore = asked.length;
    final int thrownBefore = thrown.length;
    try {
      await Scrollable.ensureVisible(one.element, alignment: 0.4);
      await pump(200);
    } catch (_) {/* it stands in nothing that scrolls */}
    final RenderObject? drawn =
        one.element.mounted ? one.element.findRenderObject() : null;
    if (drawn is! RenderBox || !drawn.attached) {
      return <String, Object?>{'gone': true};
    }
    final Offset at = drawn.localToGlobal(drawn.size.center(Offset.zero));
    final HitTestResult hit = tester.hitTestOnBinding(at);
    final bool isReached = hit.path.any((HitTestEntry<HitTestTarget> entry) =>
        entry.target == drawn ||
        entry.target is RenderObject &&
            _isUnder(entry.target as RenderObject, drawn));
    await tester.tapAt(at);
    await pump(200);
    final List<String> atOnce = snack;
    await settle();
    final List<String> after = written;
    final Set<String> was = before.toSet();
    final Map<String, Object?> fact = <String, Object?>{
      'round': round,
      'at': place ?? from,
      'line': one.line,
      'label': one.label,
      'kind': one.kind,
      if (!isReached) 'covered': true,
      if (from != _stand) 'to': _stand,
      'asked': asked.skip(askedBefore).toList(),
      'new': after
          .where((String text) => !was.contains(text))
          .take(8)
          .map((String text) => _short(text, 60))
          .toList(),
      'gone': before.where((String text) => !after.contains(text)).length,
      if ({...atOnce, ...snack}.isNotEmpty)
        'said': {...atOnce, ...snack}.toList(),
      if (thrown.length > thrownBefore)
        'thrown': thrown.skip(thrownBefore).toSet().toList(),
    };
    write(fact);
    return fact;
  }

  static bool _isUnder(RenderObject low, RenderObject high) {
    RenderObject? at = low;
    while (at != null) {
      if (at == high) {
        return true;
      }
      at = at.parent;
    }
    return false;
  }

  /// What the phone itself was asked to say at the foot of the screen.
  final List<String> toasts = <String>[];

  List<String> get snack => <String>[
        ...toasts,
        for (final Element element in _all)
          if (element.widget is SnackBar) _labelOf(element),
      ];

  Future<void> hearItOut() async {
    toasts.clear();
    for (int past = 0; past < 60 && snack.isNotEmpty; past++) {
      navigatorKey.currentContext == null
          ? null
          : ScaffoldMessenger.of(navigatorKey.currentContext!).clearSnackBars();
      await pump(200);
    }
  }

  Future<void> back() async {
    await tester.binding.handlePopRoute();
    await settle(most: 5000);
  }

  /// Looks at the page that is open: what it says, how much of it is the server's, and a picture of it.
  Future<void> look(String why) async {
    final List<String> texts = written;
    final Set<String> all = texts.toSet();
    final List<String> ofTheServer = _answered
        .where((String value) => all.any((String text) => text.contains(value)))
        .take(40)
        .toList();
    final String page = here.isEmpty ? '?' : here.last;
    final String key = '$_stand ${_openKind()}';
    String? picture;
    if (_photographed.add(key)) {
      picture = await photograph('${page}_${_openKind()}');
    }
    write(<String, Object?>{
      'round': round,
      'page': _stand,
      'why': why,
      'texts': texts.length,
      'server': ofTheServer.length,
      'such':
          ofTheServer.take(5).map((String value) => _short(value, 40)).toList(),
      if (picture != null) 'picture': picture,
      'html': _all.where((Element element) => element.widget is Html).length,
      'fields': _all
          .where((Element element) => element.widget is EditableText)
          .length,
      if (thrown.isNotEmpty) 'thrown': thrown.toSet().toList(),
      'asked': asked
          .map((Map<String, Object?> one) =>
              '${one['status']} ${one['method']} ${one['path']}')
          .toSet()
          .toList(),
    });
    asked.clear();
    thrown.clear();
  }

  String _openKind() =>
      _all.any((Element element) => element.widget is BottomSheet)
          ? 'sheet'
          : _all.any((Element element) =>
                  element.widget is Dialog || element.widget is AlertDialog)
              ? 'dialog'
              : '';

  /// What ends the session or the account itself.
  final Set<String> never = <String>{};

  /// The arrow back and the cross of a sheet: they end the page, so they are touched when everything else has been.
  static final RegExp _closers = RegExp(
      r'custom_app_bar_widget|lavkoo_sheet_head|icon (e092|e093|e5c4|e16a|f571|f572|f647)');

  /// Touches everything of the page once, and everything of the pages that opens, and comes back to where it began.
  Future<void> explore(
      {int depth = 4,
      required Future<void> Function() again,
      RegExp? leave,
      int most = 400}) async {
    await look('explore');
    final String home = _stand;
    final int floor = _routes;
    int touches = 0;
    for (;;) {
      if (touches++ > most) {
        return;
      }
      await hearItOut();
      final List<({Element element, String line, String label, String kind})>
          left = touchable.where((one) => _isNew(one, leave)).toList();
      final List<({Element element, String line, String label, String kind})>
          first = left
              .where((one) => !_closers.hasMatch('${one.line} ${one.label}'))
              .toList();
      if (first.isEmpty && await _scrollOn()) {
        continue; // What lies further down is made only when it is scrolled to.
      }
      if (left.isEmpty) {
        return;
      }
      final ({Element element, String line, String label, String kind}) one =
          (first.isEmpty ? left : first).first;
      _take(one);
      await touch(one, place: home);
      if (_stand == home) {
        continue;
      }
      // A choice of a menu closes the menu and opens its page in the same place.
      if (depth > 0 &&
          (_isDeeper(home) ||
              _routes == floor && !home.startsWith('DashboardScreen'))) {
        await explore(
            depth: depth - 1,
            again: () => _touchAgain(one),
            leave: leave,
            most: most);
      }
      for (int step = 0; step < 4 && _routes > floor; step++) {
        await back();
      }
      if (_stand != home) {
        if (_routes < floor && first.isEmpty) {
          return;
        }
        await again();
        if (_stand != home) {
          write(<String, Object?>{'round': round, 'lost': home, 'at': _stand});
          return;
        }
      }
    }
  }

  Future<void> _touchAgain(
      ({Element element, String line, String label, String kind}) one) async {
    await hearItOut();
    final List<({Element element, String line, String label, String kind})>
        same = touchable.where((other) => other.line == one.line).toList();
    if (same.isEmpty) {
      return;
    }
    await tester.tapAt(tester.getCenter(find.byElementPredicate(
        (Element element) =>
            element ==
            (same.where((other) => other.label == one.label).firstOrNull ??
                    same.first)
                .element)));
    await pump(200);
    await settle();
  }

  bool _isDeeper(String home) => _routes > int.parse(home.split('#').last);

  String get _page => here.isEmpty ? '' : here.last;

  bool _isAWord(String label) =>
      label.split(' / ').any(words.contains) ||
      label.startsWith('icon') ||
      label.contains(RegExp(r'\.(png|svg)'));

  /// A row of the server's data is touched twice; a button for every word it wears.
  bool _isARow(String label) =>
      !_isAWord(label) || label.contains(RegExp(r'\d'));

  String _keyOf(
          ({Element element, String line, String label, String kind}) one) =>
      '$_page ${one.line} ${_isAWord(one.label) ? one.label : _touchedOfALine['$_page ${one.line}'] ?? 0}';

  bool _isNew(({Element element, String line, String label, String kind}) one,
          RegExp? leave) =>
      !_touched.contains(_keyOf(one)) &&
      (_touchedOfALine['$_page ${one.line}'] ?? 0) <
          (_isARow(one.label) ? 2 : 24) &&
      !one.label.split(' / ').any(never.contains) &&
      !(leave?.hasMatch('${one.line} ${one.label}') ?? false);

  void _take(({Element element, String line, String label, String kind}) one) {
    _touched.add(_keyOf(one));
    _touchedOfALine['$_page ${one.line}'] =
        (_touchedOfALine['$_page ${one.line}'] ?? 0) + 1;
  }

  final Map<String, double> _scrolled = <String, double>{};

  Iterable<ScrollableState> _scrollables(Axis axis) => <ScrollableState>[
        for (final Element element in _all)
          if (element is StatefulElement &&
              element.state is ScrollableState &&
              !_isInside<EditableText>(element) &&
              (ModalRoute.of(element)?.isCurrent ?? true))
            element.state as ScrollableState,
      ].where((ScrollableState one) =>
          one.position.axis == axis && one.position.hasContentDimensions);

  /// The tallest page that scrolls, wherever it stands.
  ScrollableState? get _tallest {
    double tall(ScrollableState one) =>
        (one.context.findRenderObject()! as RenderBox).size.height;
    final List<ScrollableState> all = _scrollables(Axis.vertical)
        .where((ScrollableState one) =>
            one.position.maxScrollExtent > 4 && tall(one) > 200)
        .toList()
      ..sort(
          (ScrollableState a, ScrollableState b) => tall(b).compareTo(tall(a)));
    return all.firstOrNull;
  }

  ScrollableState? get _longest {
    ScrollableState? largest;
    double height = 200;
    for (final ScrollableState one in _scrollables(Axis.vertical)) {
      final double tall =
          (one.context.findRenderObject()! as RenderBox).size.height;
      if (tall > height &&
          one.position.maxScrollExtent > one.position.pixels + 4) {
        largest = one;
        height = tall;
      }
    }
    return largest;
  }

  Future<bool> _scrollOn() async {
    final int times = (_scrolled[_stand] ?? 0).toInt();
    if (times > 14) {
      return false;
    }
    _scrolled[_stand] = times + 1;
    for (final ScrollableState row in _scrollables(Axis.horizontal)) {
      if (row.position.maxScrollExtent > row.position.pixels + 4) {
        row.position.jumpTo(
            (row.position.pixels + 300).clamp(0, row.position.maxScrollExtent));
        await settle(most: 5000);
        return true;
      }
    }
    final ScrollableState? page = _longest;
    if (page == null) {
      return false;
    }
    page.position.jumpTo((page.position.pixels +
            (page.context.findRenderObject()! as RenderBox).size.height * 0.7)
        .clamp(0, page.position.maxScrollExtent));
    await settle(most: 5000);
    await look('further down');
    return true;
  }

  Future<void> scrollBy(double far) async {
    final List<ScrollableState> all = _scrollables(Axis.vertical).toList()
      ..sort((ScrollableState a, ScrollableState b) => (b.context
              .findRenderObject()! as RenderBox)
          .size
          .height
          .compareTo((a.context.findRenderObject()! as RenderBox).size.height));
    final ScrollPosition position = all.first.position;
    position.jumpTo((position.pixels + far).clamp(0, position.maxScrollExtent));
    await settle(most: 6000);
  }

  /// The finger pulls the page down to have it read again.
  Future<void> pullDown() async {
    await tester.fling(find.byType(RefreshIndicator).hitTestable().last,
        const Offset(0, 420), 1200,
        warnIfMissed: false);
    await settle(most: 6000);
  }

  /// The page in words: what is written, the fields and what they hold, what can be touched.
  String describe(String part) => <String>[
        'at $_stand',
        if (part.isEmpty || part.contains('w'))
          'written: ${written.where((String text) => text.runes.first < 0xE000 || text.runes.first > 0x110000).join(' | ')}',
        if (part.isEmpty || part.contains('f'))
          for (final (int at, Element element) in _all
              .where((Element element) => element.widget is TextField)
              .indexed)
            'field #$at ${(element.widget as TextField).decoration?.labelText ?? (element.widget as TextField).decoration?.hintText ?? ''} = ${(element.widget as TextField).controller?.text}',
        if (part.isEmpty || part.contains('t'))
          for (final ({
            Element element,
            String line,
            String label,
            String kind
          }) one in touchable)
            'touch ${one.line} ${one.kind} ${one.label}',
      ].join('\n');

  static String _fileName(String name) {
    final String plain = name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');

    return plain.length > 80 ? plain.substring(0, 80) : plain;
  }

  static String _bare(String text) => text
      .replaceAll(RegExp('[\u200e\u200f\u2066-\u2069]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Of the values of each answer, those that stand on the page, which is read from its top to its end.
  Future<Map<String, List<String>>> standing() async {
    final Set<String> texts = <String>{};
    final ScrollPosition? page = _tallest?.position;
    void read() => texts.addAll(written.map(_bare));
    page?.jumpTo(0);
    await settle(most: 6000);
    read();
    for (int step = 0;
        page != null &&
            step < 40 &&
            page.hasPixels &&
            page.pixels < page.maxScrollExtent - 1;
        step++) {
      page.jumpTo((page.pixels + 450).clamp(0, page.maxScrollExtent));
      await settle(most: 4000);
      read();
    }
    if (page?.hasPixels ?? false) {
      page!.jumpTo(0);
      await settle(most: 3000);
    }
    final String all = texts.join('\n');
    final Set<double> numbers = <double>{
      for (final RegExpMatch one in RegExp(r'\d[\d,]*(\.\d+)?').allMatches(all))
        double.tryParse(one[0]!.replaceAll(',', '')) ?? -1,
    };
    final Map<String, List<String>> found = <String, List<String>>{};
    answers.forEach((String path, Object? answer) {
      final Set<String> values = <String>{};
      void walk(Object? part) {
        if (part is Map) {
          part.values.forEach(walk);
        } else if (part is List) {
          part.forEach(walk);
        } else {
          final String text = _bare('${part ?? ''}');
          final double? number = double.tryParse(text);
          if (number != null
              ? number.abs() > 9 &&
                  (numbers.contains(number.abs()) ||
                      numbers.contains(
                          double.parse(number.abs().toStringAsFixed(2))))
              : text.length > 3 && all.contains(text)) {
            values.add(text);
          }
        }
      }

      walk(answer);
      if (values.isNotEmpty) {
        found[path] = (values.toList()
              ..sort((String a, String b) => b.length.compareTo(a.length)))
            .take(12)
            .toList();
      }
    });
    return found;
  }

  /// Down the page until [wanted] is on it.
  Future<void> scrollTo(Finder wanted) =>
      scrollUntil(() => wanted.evaluate().isNotEmpty);

  /// Goes down the page until [isThere], and from its top once more to where it began.
  Future<void> scrollUntil(bool Function() isThere) async {
    double? began;
    bool isAgain = false;
    for (int step = 0; step < 30 && !isThere(); step++) {
      final ScrollableState? page = _tallest;
      if (page == null) {
        return;
      }
      began ??= page.position.pixels;
      if (isAgain && page.position.pixels >= began) {
        return;
      }
      if (page.position.pixels >= page.position.maxScrollExtent) {
        if (isAgain || began <= 0) {
          return;
        }
        isAgain = true;
        page.position.jumpTo(0);
        await pump(200);
        continue;
      }
      page.position.jumpTo(
          (page.position.pixels + 500).clamp(0, page.position.maxScrollExtent));
      await pump(200);
    }
  }
}

class _Heard extends http.BaseClient {
  _Heard(this._explorer);

  final AnExplorer _explorer;
  final http.Client _client = IOClient();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    _explorer._underWay++;
    final Stopwatch began = Stopwatch()..start();
    int? status;
    String said = '';
    try {
      final http.StreamedResponse answer = await _client.send(request);
      final List<int> body = await answer.stream.toBytes();
      status = answer.statusCode;
      said = utf8.decode(body, allowMalformed: true);
      return http.StreamedResponse(
          Stream<List<int>>.value(body), answer.statusCode,
          contentLength: body.length,
          request: request,
          headers: answer.headers,
          isRedirect: answer.isRedirect,
          reasonPhrase: answer.reasonPhrase);
    } finally {
      _explorer._underWay--;
      if ('$status'.startsWith('2')) _explorer.answered.add(request.url.path);
      final bool isAForm = request is http.MultipartRequest;
      _explorer.asked.add(<String, Object?>{
        'method': request.method,
        'path': request.url.path,
        if (request.url.query.isNotEmpty) 'query': request.url.query,
        if (isAForm)
          'sent': '${<String>[
            for (final String key in request.fields.keys)
              if (!key.contains('password'))
                '$key: ${AnExplorer._short(request.fields[key], 60)}'
          ]} files ${request.files.map((http.MultipartFile file) => file.field).toList()}',
        'status': status,
        'ms': began.elapsedMilliseconds,
        if (status == null || status >= 400)
          'said': AnExplorer._short(said, 300),
      });
    }
  }
}
