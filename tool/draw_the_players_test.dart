// The players are drawn against the platform they speak to, whose interfaces come with them.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_pdfviewer_platform_interface/pdfviewer_platform_interface.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product_details/domain/services/product_details_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_details_widget.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_ground.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Draws what opens a sound, a film, a document and a file nobody can show here: waiting, standing, running and refused, by
/// day and by night, in both languages. FILES is a folder with a `film.mp4`, a `sound.mp3`, a `paper.pdf` and a
/// `locked.pdf` that opens with a password, and with `film.png`, one picture of the film; they are read from it over this machine's own address, and `ffprobe` and `pdfinfo`
/// say how long and how large they are, as the phone would. The viewer of the document asks for no page in a test, so its
/// pages stay white, and it draws the bar of a desk at their edge that no phone shows.
///
///     FILES=/some/folder PICTURES=/some/folder flutter test tool/draw_the_players_test.dart
///
/// `ONLY=paper` draws those pages alone, `LETTERS=1.3` draws larger letters, `STILL=1` less movement, `WIDTH` and `TALL` another phone.
void main() {
  final Map<String, String> asked = Platform.environment;
  final String files = asked['FILES']!;
  final Size phone = Size(double.parse(asked['WIDTH'] ?? '390'),
      double.parse(asked['TALL'] ?? '844'));
  late HttpServer shop;
  late ui.Image still;

  setUpAll(() async {
    HttpOverrides.global = null;
    for (final dynamic family
        in json.decode(await rootBundle.loadString('FontManifest.json'))
            as List<dynamic>) {
      final FontLoader loader = FontLoader(family['family'] as String);
      for (final dynamic font in family['fonts'] as List<dynamic>) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    final ui.Codec codec = await ui
        .instantiateImageCodec(File('$files/film.png').readAsBytesSync());
    still = (await codec.getNextFrame()).image;
    shop = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    shop.listen((HttpRequest wanted) async {
      final File file = File('$files${wanted.uri.path}');
      if (wanted.uri.path.startsWith('/slow')) return;
      if (file.existsSync()) {
        wanted.response.add(file.readAsBytesSync());
      } else {
        wanted.response.statusCode = HttpStatus.notFound;
      }
      await wanted.response.close();
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('vn.hunghd/downloader'), (_) async => null);
    await FlutterDownloader.initialize();
  });
  tearDownAll(() => shop.close(force: true));

  const String name = 'Umbra Silk Rose cream';
  Future<void> press(WidgetTester tester, IconData picture) async {
    await tester.tap(find.byIcon(picture).last);
    await _wait(tester, 4);
  }

  final Map<String, (String, Future<void> Function(WidgetTester)?)> pages =
      <String, (String, Future<void> Function(WidgetTester)?)>{
    'sound': ('sound.mp3', null),
    'sound-running': (
      'sound.mp3',
      (WidgetTester tester) => press(tester, Icons.play_arrow_rounded)
    ),
    'sound-refused': ('gone.mp3', null),
    'film': ('film.mp4', null),
    'film-waiting': ('slow.mp4', null),
    'film-running': (
      'film.mp4',
      (WidgetTester tester) => press(tester, Icons.play_arrow_rounded)
    ),
    'film-refused': ('gone.mp4', null),
    'film-whole': (
      'film.mp4',
      (WidgetTester tester) => press(tester, Icons.fullscreen_rounded)
    ),
    'film-whole-turned': (
      'film.mp4',
      (WidgetTester tester) async {
        await press(tester, Icons.fullscreen_rounded);
        tester.view.physicalSize = phone.flipped * 2;
        await _wait(tester, 2);
      }
    ),
    'paper': ('paper.pdf', null),
    'paper-last': (
      'paper.pdf',
      (WidgetTester tester) async {
        await press(tester, Icons.keyboard_arrow_down_rounded);
        await press(tester, Icons.keyboard_arrow_down_rounded);
      }
    ),
    'paper-choosing': (
      'paper.pdf',
      (WidgetTester tester) async {
        await tester.tap(find.byType(TextButton));
        await _wait(tester, 4);
      }
    ),
    'paper-locked': ('locked.pdf', null),
    'paper-wrong-password': (
      'locked.pdf',
      (WidgetTester tester) async {
        await tester.enterText(find.byType(EditableText), 'rose');
        await tester.pump();
        await tester.tap(find.byType(FilledButton));
        await _wait(tester, 10);
      }
    ),
    'paper-waiting': ('slow.pdf', null),
    'paper-refused': ('gone.pdf', null),
    'file': ('Rose-cream-guide.zip', null),
  };

  for (final Brightness light in Brightness.values) {
    if (asked['LOOK'] != null && asked['LOOK'] != light.name) continue;
    for (final String language in const <String>['ar', 'en']) {
      if (asked['LANGUAGE'] != null && asked['LANGUAGE'] != language) continue;
      for (final MapEntry(key: page, value: (file, act)) in pages.entries) {
        if (asked['ONLY'] != null && !page.contains(asked['ONLY']!)) continue;
        testWidgets('$page ${light.name} $language',
            (WidgetTester tester) async {
          tester.view
            ..physicalSize = phone * 2
            ..devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          if (asked['LETTERS'] case final String letters) {
            tester.platformDispatcher.textScaleFactorTestValue =
                double.parse(letters);
            addTearDown(
                tester.platformDispatcher.clearTextScaleFactorTestValue);
          }
          if (asked['STILL'] != null) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(disableAnimations: true);
            addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
          }
          LavkooType.readIn(language);
          rootBundle.clear();
          debugDisableShadows = false;
          VideoPlayerPlatform.instance = _Films(files, still);
          AudioplayersPlatformInterface.instance = _Sounds(files);
          GlobalAudioplayersPlatformInterface.instance = _Quiet();
          PdfViewerPlatform.instance = _Papers('$files/paper.pdf');

          await tester
              .pumpWidget(ChangeNotifierProvider<ProductDetailsController>(
            create: (_) => ProductDetailsController(
                productDetailsServiceInterface: _NoShop()),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: lavkooTheme(light, languageCode: language),
              locale: Locale(language),
              supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalization.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const LavkooGroundWidget(child: SizedBox()),
            ),
          ));
          await _wait(tester, 3);
          showPreview('http://127.0.0.1:${shop.port}/$file', name, file,
              tester.element(find.byType(LavkooGroundWidget)));
          await _wait(tester, 10);
          await act?.call(tester);

          final OffsetLayer layer =
              tester.binding.renderViews.first.debugLayer! as OffsetLayer;
          await tester.runAsync(() async {
            final ui.Image picture =
                await layer.toImage(Offset.zero & tester.view.physicalSize);
            final ByteData? bytes =
                await picture.toByteData(format: ui.ImageByteFormat.png);
            File(
                '${asked['PICTURES'] ?? 'build/pictures'}/$page-${light.name}-$language.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(bytes!.buffer.asUint8List());
          });
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(minutes: 1));
          debugDisableShadows = true;
        });
      }
    }
  }
}

/// Its words arrive first, then its file, then everything moves to its end.
Future<void> _wait(WidgetTester tester, int turns) async {
  for (int turn = 0; turn < turns; turn++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pump(const Duration(milliseconds: 250));
  }
}

String _fileOf(String folder, String address) =>
    '$folder${Uri.parse(address).path}';

Duration _lengthOf(String file) {
  final ProcessResult told = Process.runSync('ffprobe', <String>[
    ...'-v error -show_entries format=duration -of csv=p=0'.split(' '),
    file,
  ]);

  return Duration(
      milliseconds: (double.parse('${told.stdout}'.trim()) * 1000).round());
}

class _NoShop implements ProductDetailsServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Films extends VideoPlayerPlatform {
  _Films(this.files, this.still);

  final String files;
  final ui.Image still;
  final StreamController<VideoEvent> _told = StreamController<VideoEvent>();

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose(int playerId) async {}

  @override
  Future<int?> create(DataSource dataSource) async {
    final String file = _fileOf(files, dataSource.uri!);
    if (File(file).existsSync()) {
      _told.add(VideoEvent(
        eventType: VideoEventType.initialized,
        duration: _lengthOf(file),
        size: Size(still.width.toDouble(), still.height.toDouble()),
      ));
    } else if (!file.contains('slow')) {
      _told.addError(PlatformException(code: 'no film', message: 'no film'));
    }

    return 1;
  }

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) =>
      create(options.dataSource);

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _told.stream;

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> play(int playerId) async {}

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Future<Duration> getPosition(int playerId) async =>
      const Duration(seconds: 4);

  @override
  Widget buildView(int playerId) => RawImage(image: still, fit: BoxFit.fill);

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      buildView(options.playerId);
}

class _Sounds extends AudioplayersPlatformInterface {
  _Sounds(this.files);

  final String files;
  final StreamController<AudioEvent> _told =
      StreamController<AudioEvent>.broadcast();
  int _length = 0;
  bool _isPlaying = false;

  @override
  Future<void> resume(String playerId) async => _isPlaying = true;

  @override
  Stream<AudioEvent> getEventStream(String playerId) => _told.stream;

  @override
  Future<void> setSourceUrl(String playerId, String url,
      {bool? isLocal, String? mimeType}) async {
    final String file = _fileOf(files, url);
    if (!File(file).existsSync()) {
      return _told.addError(PlatformException(code: 'no sound'));
    }
    _length = _lengthOf(file).inMilliseconds;
    _told
      ..add(const AudioEvent(
          eventType: AudioEventType.prepared, isPrepared: true))
      ..add(AudioEvent(
          eventType: AudioEventType.duration,
          duration: Duration(milliseconds: _length)));
  }

  @override
  Future<int?> getDuration(String playerId) async => _length;

  @override
  Future<int?> getCurrentPosition(String playerId) async =>
      _isPlaying ? _length * 2 ~/ 5 : 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _Quiet extends GlobalAudioplayersPlatformInterface {
  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() =>
      const Stream<GlobalAudioEvent>.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// How large the pages are, in the words the phone answers in.
class _Papers extends PdfViewerPlatform {
  _Papers(this.file);

  final String file;

  static final RegExp _size = RegExp(r'Page\s+\d+ size:\s+([\d.]+) x ([\d.]+)');

  late final List<RegExpMatch> _pages = _size
      .allMatches(
          '${Process.runSync('pdfinfo', <String>['-l', '99', file]).stdout}')
      .toList();

  @override
  Future<String?> initializePdfRenderer(
          Uint8List documentBytes, String documentID,
          [String? password]) async =>
      '${_pages.length}';

  @override
  Future<List<dynamic>?> getPagesWidth(String documentID) async =>
      <double>[for (final RegExpMatch page in _pages) double.parse(page[1]!)];

  @override
  Future<List<dynamic>?> getPagesHeight(String documentID) async =>
      <double>[for (final RegExpMatch page in _pages) double.parse(page[2]!)];

  @override
  Future<void> closeDocument(String documentID) async {}
}
