import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_day_bars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_quantity_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/home/screens/home_page_screen.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/sales_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;
import 'package:syriacosmeticsmanger/main.dart' show navigatorKey;
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../test/served_world/a_phone_of_the_tests.dart';
import '../test/served_world/served_world.dart';
import 'pages_of_the_counter.dart';

/// Films how the app moves, one picture for each sixtieth of a second of its own clock, however long the computer needs for one:
/// what the film shows is what a phone draws when it keeps up. The whole app runs over a real server of this machine that holds
/// invented data.
///
///     FILM=today LOOK=dark LANGUAGE=ar PICTURES=/some/folder SELLER_EMAIL=... SELLER_PASSWORD=... flutter test \
///       --dart-define=SHOP_ADDRESS=http://127.0.0.1:8420 --dart-define=GCC_STOREFRONTS_ENABLED=true tool/film_a_movement_test.dart
///     ffmpeg -framerate 60 -i /some/folder/%05d.png -c:v libx264 -crf 24 -pix_fmt yuv420p -movflags +faststart today.mp4
///
/// `FILM` is one of [_films]. A circle stands where the finger is.
///
/// `COUNT=1` keeps no pictures and counts instead what each movement asks of a phone: how many parts were built anew in a
/// picture, which ones, and which photographs were decoded larger than they stand. Its milliseconds are those of a slow
/// build on a computer and only good for comparing two movements with each other.
const Size _phone = Size(390, 844);
const double _density = 1.4;
const Duration _frame = Duration(microseconds: 16667);

final Map<String, String> _asked = Platform.environment;
final bool _isInEnglish = _asked['LANGUAGE'] == 'en';
final bool _onlyCounts = _asked['COUNT'] == '1';

final Map<String, Future<void> Function(_Film film)> _films =
    <String, Future<void> Function(_Film film)>{
  'today': _today,
  'sales': _sales,
  'bar': _theBar,
  'swipe': _aSwipe,
  'order': _anOrder,
  'stock': _theStock,
  'lists': _theLists,
};

void main() {
  testWidgets('a movement', (WidgetTester tester) async {
    final _Film film = _Film(tester, _asked['PICTURES'] ?? 'build/film');
    final void Function(FlutterErrorDetails)? tellsTheTest =
        FlutterError.onError;
    debugDisableShadows = false;
    try {
      await film.startTheApp();
      await _films[_asked['FILM'] ?? 'today']!(film);
    } finally {
      FlutterError.onError = tellsTheTest;
      debugOnRebuildDirtyWidget = null;
      debugOnPaintImage = null;
      debugDisableShadows = true;
    }
    film.tell(_asked['FILM'] ?? 'today');
    debugPrint('KEPT ${film.kept} pictures');
  }, timeout: const Timeout(Duration(minutes: 20)));
}

/// The first page as it opens, and its days read with a finger.
Future<void> _today(_Film film) async {
  await film.signIn(look: 2100);
  final Rect days = film.placeOf(find.byType(LavkooDayBarsWidget));
  await film.draw(<Offset>[
    film.along(days, .96),
    film.along(days, .30),
    film.along(days, .72),
  ], during: 2200);
  await film.look(700);
}

/// The sheet of the sales: it rises, another period is chosen, and it is put away by hand.
Future<void> _sales(_Film film) async {
  await film.signIn();
  await film.settle();
  await film.look(300);
  openTheSales(film.tester.element(find.byType(HomePageScreen)));
  await film.look(1300);
  final Rect periods = film.placeOf(find
      .byWidgetPredicate((Widget part) => part is LavkooSegmentsWidget)
      .last);
  await film.touch(film.along(periods, .5), look: 1500);
  await film.touch(film.along(periods, .84), look: 1500);
  final Rect sheet = film.placeOf(find.byType(LavkooSheetWidget));
  await film.draw(<Offset>[
    Offset(_phone.width / 2, sheet.top + 14),
    Offset(_phone.width / 2, _phone.height - 40),
  ], during: 420);
  await film.look(900);
}

/// The lamp of the bar and the pages behind it.
Future<void> _theBar(_Film film) async {
  await film.signIn();
  await film.settle();
  for (final int place in <int>[1, 2, 3, 4]) {
    await film.touchThePlace(place);
    await film.settle();
  }
  await film.touchThePlace(0);
  await film.settle();
  await film.look(300);
  for (final int place in <int>[1, 3, 4, 2, 0]) {
    await film.touchThePlace(place, look: 950);
  }
  await film.look(400);
}

/// An order is pushed aside to its next step, let go too early and then far enough.
Future<void> _aSwipe(_Film film) async {
  await film.signIn();
  await film.open(pagesOfTheCounter['orders-pending']!());
  final Rect card = film.placeOf(find.byType(LavkooSwipeRowWidget));
  await film.look(300);
  await film.draw(<Offset>[film.along(card, .25), film.along(card, .43)],
      during: 520);
  await film.look(600);
  await film
      .draw(<Offset>[film.along(card, .2), film.along(card, .66)], during: 720);
  await film.look(1500);
}

/// The page of an order from its stage to its foot, and the question before its next step.
Future<void> _anOrder(_Film film) async {
  await film.signIn();
  await film.open(pagesOfTheCounter['order-details']!());
  await film.look(400);
  await film.fling(to: -1500);
  await film.fling(to: 1700);
  await film.touch(Offset(film.isInEnglish ? 200 : 180, _phone.height - 48),
      look: 1700);
}

/// What is left of a product is drawn up in its bottle.
Future<void> _theStock(_Film film) async {
  await film.signIn();
  await film.open(pagesOfTheCounter['product-restock']!());
  await film.settle();
  final Finder bottle = find.byType(LavkooQuantityWidget);
  if (bottle.evaluate().isEmpty) throw StateError('No bottle stands here');
  final Rect place = film.placeOf(bottle);
  final Offset hand = film.along(place, .16);
  await film.look(300);
  await film.draw(<Offset>[hand, hand.translate(0, -60)], during: 900);
  await film.look(400);
  await film.draw(<Offset>[hand, hand.translate(0, 85)], during: 900);
  await film.look(700);
}

/// The long lists of the app, thrown three times each.
Future<void> _theLists(_Film film) async {
  await film.signIn();
  film.tell('signing in');
  for (final (int place, String name) in <(int, String)>[
    (0, 'the first page'),
    (1, 'orders'),
    (2, 'the till'),
    (3, 'products'),
    (4, 'more'),
  ]) {
    await film.touchThePlace(place);
    await film.settle();
    film.tell('opening $name');
    for (int time = 0; time < 3; time++) {
      await film.fling(to: -2200);
    }
    film.tell('throwing $name');
    await film.settle();
    film.tell('$name at rest');
  }
}

class _Film {
  _Film(this.tester, this.folder) {
    if (!_onlyCounts) return;
    debugOnRebuildDirtyWidget = (Element part, bool _) {
      _builtNow++;
      _names.update('${part.widget.runtimeType}', (int times) => times + 1,
          ifAbsent: () => 1);
    };
    debugOnPaintImage = (ImageSizeInfo photo) {
      if (photo.decodedSizeInBytes > 2 * photo.displaySizeInBytes &&
          photo.decodedSizeInBytes > 256 * 1024) {
        _tooLarge['${photo.source}'.split('/').last] =
            '${photo.imageSize} for ${photo.displaySize}';
      }
    };
  }

  final WidgetTester tester;
  final String folder;
  final bool isInEnglish = _isInEnglish;
  Offset? _finger;
  int kept = 0;

  int _builtNow = 0;
  final List<int> _built = <int>[];
  final List<int> _spent = <int>[];
  final Map<String, int> _names = <String, int>{};
  final Map<String, String> _tooLarge = <String, String>{};

  /// What was counted since it was asked last.
  void tell(String movement) {
    if (_onlyCounts && _built.isNotEmpty) {
      _spent.sort();
      final List<MapEntry<String, int>> names = _names.entries.toList()
        ..sort((MapEntry<String, int> one, MapEntry<String, int> other) =>
            other.value.compareTo(one.value));
      debugPrint('COUNT $movement: ${_built.length} pictures, '
          '${_built.where((int parts) => parts > 0).length} of them built something, '
          '${_built.reduce((int one, int other) => one + other)} parts in all, '
          'at most ${_built.reduce((int one, int other) => one > other ? one : other)}; '
          'half under ${_spent[_spent.length ~/ 2] / 1000} ms, '
          'nine of ten under ${_spent[_spent.length * 9 ~/ 10] / 1000} ms; '
          '${names.take(8).map((MapEntry<String, int> name) => '${name.key} ${name.value}').join(', ')}');
      _tooLarge.forEach((String photo, String sizes) =>
          debugPrint('LARGE $movement: $photo $sizes'));
    }
    _built.clear();
    _spent.clear();
    _names.clear();
    _tooLarge.clear();
  }

  Future<void> startTheApp() async {
    tester.view.physicalSize = _phone * _density;
    tester.view.devicePixelRatio = _density;
    addTearDown(tester.view.reset);
    HttpOverrides.global = OnlyThisMachine();
    await tester.runAsync(() => beAPhone(tester.binding));
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.theme: _asked['LOOK'] == 'dark',
      AppConstants.languageCode: isInEnglish ? 'en' : 'ar',
      AppConstants.countryCode: isInEnglish ? 'US' : 'SY',
    });
    // ignore: invalid_use_of_visible_for_testing_member
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    await tester.runAsync(() async {
      await Firebase.initializeApp();
      await app.main();
    });
    FlutterError.onError = (FlutterErrorDetails details) =>
        debugPrint('WRONG ${details.exceptionAsString().split('\n').first}');
    await _until(find.byType(LoginScreen));
  }

  /// Signs in, and with [look] films the first page from its first moment.
  Future<void> signIn({int look = 0}) async {
    await tester.enterText(
        find.byType(TextField).at(0), _asked['SELLER_EMAIL']!);
    await tester.enterText(
        find.byType(TextField).at(1), _asked['SELLER_PASSWORD']!);
    await tester.tap(
        find.text(getTranslated('login', navigatorKey.currentContext!)!).last);
    await _until(find.byType(DashboardScreen));
    if (look > 0) {
      await _until(find.byType(LavkooDayBarsWidget));
      await this.look(look);
    } else {
      await settle();
    }
  }

  Future<void> open(Widget page) async {
    navigatorKey.currentState!
        .push<void>(MaterialPageRoute<void>(builder: (_) => page));
    await settle();
    await settle();
  }

  /// Lets the answers of the server come and what they move come to rest, without filming it.
  Future<void> settle() async {
    for (int round = 0; round < 45; round++) {
      await _pass(const Duration(milliseconds: 100), real: 60);
    }
  }

  Future<void> _until(Finder wanted) async {
    for (int round = 0; round < 400 && wanted.evaluate().isEmpty; round++) {
      await _pass(const Duration(milliseconds: 50), real: 50);
    }
    expect(wanted, findsWidgets);
  }

  Future<void> _pass(Duration time, {int real = 0}) async {
    if (real > 0) {
      await tester
          .runAsync(() => Future<void>.delayed(Duration(milliseconds: real)));
    }
    _builtNow = 0;
    final Stopwatch watch = Stopwatch()..start();
    await tester.pump(time);
    _spent.add(watch.elapsedMicroseconds);
    _built.add(_builtNow);
    tester.takeException();
  }

  Future<void> look(int milliseconds) async {
    final int frames = milliseconds * 1000 ~/ _frame.inMicroseconds;
    for (int frame = 0; frame < frames; frame++) {
      await _keep();
    }
  }

  Future<void> _keep() async {
    await _pass(_frame, real: 1);
    if (_onlyCounts) return;
    final OffsetLayer page =
        tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final ui.Image drawn =
          await page.toImage(Offset.zero & _phone * _density);
      final ui.Image picture = _withTheFinger(drawn);
      final ByteData bytes =
          (await picture.toByteData(format: ui.ImageByteFormat.png))!;
      File('$folder/${(kept++).toString().padLeft(5, '0')}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes.buffer.asUint8List());
      drawn.dispose();
      picture.dispose();
    });
  }

  ui.Image _withTheFinger(ui.Image drawn) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder)
      ..drawImage(drawn, Offset.zero, Paint());
    if (_finger case final Offset place) {
      canvas
        ..drawCircle(place * _density, 17 * _density,
            Paint()..color = const Color(0x55FFFFFF))
        ..drawCircle(
            place * _density,
            17 * _density,
            Paint()
              ..color = const Color(0xCC053522)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4 * _density);
    }

    return recorder.endRecording().toImageSync(drawn.width, drawn.height);
  }

  Rect placeOf(Finder what) => tester.getRect(what.first);

  /// A point of it, counted from where one begins to read.
  Offset along(Rect place, double part) => Offset(
      isInEnglish
          ? place.left + place.width * part
          : place.right - place.width * part,
      place.center.dy);

  Future<void> touch(Offset place, {int look = 0}) async {
    final TestGesture finger = await tester.startGesture(place);
    if (look > 0) {
      _finger = place;
      await this.look(110);
    }
    await finger.up();
    _finger = null;
    await this.look(look);
  }

  Future<void> touchThePlace(int place, {int look = 0}) =>
      touch(along(placeOf(find.byType(LavkooNavBarWidget)), (place + .5) / 5),
          look: look);

  Future<void> draw(List<Offset> way, {required int during}) async {
    final TestGesture finger = await tester.startGesture(way.first);
    final int steps =
        during * 1000 ~/ _frame.inMicroseconds ~/ (way.length - 1);
    for (int part = 1; part < way.length; part++) {
      for (int step = 1; step <= steps; step++) {
        final Offset place = Offset.lerp(way[part - 1], way[part],
            Curves.easeInOut.transform(step / steps))!;
        await finger.moveTo(place, timeStamp: _frame * (part * steps + step));
        _finger = place;
        await _keep();
      }
    }
    await finger.up();
    _finger = null;
  }

  /// A page thrown with the thumb by [to] points a second.
  Future<void> fling({required double to}) async {
    final Offset from = Offset(_phone.width / 2, to < 0 ? 620 : 300);
    await draw(<Offset>[from, from.translate(0, to / 7)], during: 260);
    await look(900);
  }
}
