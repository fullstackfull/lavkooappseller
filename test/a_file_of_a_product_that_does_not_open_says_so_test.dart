// The players are asked through the platform they speak to, whose interfaces come with them.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:io';

import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:syncfusion_pdfviewer_platform_interface/pdfviewer_platform_interface.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/audio_preview.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/pdf_preview_flutter.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/video_preview.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// A film, a sound and a document of a product stood still for good when they could not be fetched or broke off, a sound
/// that was stopped began again at its first second, and a document with a password never opened.
void main() {
  testWidgets('a film that cannot be fetched says so, and is fetched again',
      (WidgetTester tester) async {
    final _Films films = _Films()..isReachable = false;
    VideoPlayerPlatform.instance = films;
    await _open(
        tester, const VideoPreview(url: 'http://a/f.mp4', fileName: 'f'));

    expect(find.text('This film cannot be played'), findsOneWidget);

    films.isReachable = true;
    await tester.tap(find.text('Retry'));
    await _wait(tester);

    expect(find.text('This film cannot be played'), findsNothing);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('a film that breaks off leaves the whole screen and says so',
      (WidgetTester tester) async {
    final _Films films = _Films();
    VideoPlayerPlatform.instance = films;
    await _open(
        tester, const VideoPreview(url: 'http://a/f.mp4', fileName: 'f'));
    await tester.tap(find.byIcon(Icons.fullscreen_rounded));
    await _wait(tester);
    expect(find.byType(FullScreenVideoPlayer), findsOneWidget);

    films.breakOff();
    await _wait(tester);

    expect(find.byType(FullScreenVideoPlayer), findsNothing);
    expect(find.text('This film cannot be played'), findsOneWidget);
  });

  testWidgets(
      'a sound tells its length before it is played and goes on where it was stopped',
      (WidgetTester tester) async {
    final SemanticsHandle heard = tester.ensureSemantics();
    final _Sounds sounds = _Sounds();
    AudioplayersPlatformInterface.instance = sounds;
    GlobalAudioplayersPlatformInterface.instance = _Quiet();
    await _open(
        tester, const AudioPreview(url: 'http://a/s.mp3', fileName: 's'));

    expect(find.bySemanticsLabel(RegExp('01:35')), findsWidgets);

    for (final IconData touched in const <IconData>[
      Icons.play_arrow_rounded,
      Icons.pause_rounded,
      Icons.play_arrow_rounded,
    ]) {
      await tester.tap(find.byIcon(touched));
      await _wait(tester);
    }

    heard.dispose();
    expect(sounds.fetched, 1);
    expect(sounds.asked, <String>['resume', 'pause', 'resume']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
      'a document with a password asks for it and says when it is wrong',
      (WidgetTester tester) async {
    HttpOverrides.global = null;
    PdfViewerPlatform.instance = _Papers();
    final PdfDocument paper = PdfDocument()
      ..pages.add()
      ..security.userPassword = 'iris';
    final HttpServer shop = (await tester
        .runAsync(() => HttpServer.bind(InternetAddress.loopbackIPv4, 0)))!;
    addTearDown(() => shop.close(force: true));
    final List<int> written = (await tester.runAsync(paper.save))!;
    shop.listen(
        (HttpRequest wanted) => (wanted.response..add(written)).close());
    await _open(tester,
        PdfPreview(url: 'http://127.0.0.1:${shop.port}/p.pdf', fileName: 'p'));

    expect(
        find.text('This document is locked with a password'), findsOneWidget);
    expect(find.text('This password is not right'), findsNothing);

    await _openWith(tester, 'rose');
    expect(find.text('This password is not right'), findsOneWidget);

    await _openWith(tester, 'iris');
    expect(find.text('Page 1 of 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });
}

Future<void> _openWith(WidgetTester tester, String password) async {
  await tester.enterText(find.byType(EditableText), password);
  await tester.pump();
  await tester.tap(find.text('Open the document'));
  await _wait(tester);
}

Future<void> _open(WidgetTester tester, Widget sheet) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // A page of words that is kept from the test before never arrives in this one.
  rootBundle.clear();
  await tester.pumpWidget(MaterialApp(
    theme: lavkooTheme(Brightness.light, languageCode: 'en'),
    locale: const Locale('en'),
    supportedLocales: const <Locale>[Locale('en')],
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalization.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: Scaffold(body: sheet),
  ));
  await _wait(tester);
}

/// What was asked for arrives, then everything moves to its end.
Future<void> _wait(WidgetTester tester) async {
  for (int turn = 0; turn < 8; turn++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(milliseconds: 250));
  }
}

class _Films extends VideoPlayerPlatform {
  bool isReachable = true;
  late StreamController<VideoEvent> _told;

  void breakOff() => _told.addError(_noAnswer);

  static final PlatformException _noAnswer =
      PlatformException(code: 'gone', message: 'gone');

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    _told = StreamController<VideoEvent>();
    isReachable
        ? _told.add(VideoEvent(
            eventType: VideoEventType.initialized,
            duration: const Duration(seconds: 12),
            size: const Size(160, 90)))
        : _told.addError(_noAnswer);

    return 1;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _told.stream;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();

  @override
  Future<void> dispose(int playerId) async {}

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
}

class _Sounds extends AudioplayersPlatformInterface {
  final StreamController<AudioEvent> _told =
      StreamController<AudioEvent>.broadcast();
  final List<String> asked = <String>[];
  int fetched = 0;

  @override
  Stream<AudioEvent> getEventStream(String playerId) => _told.stream;

  @override
  Future<void> setSourceUrl(String playerId, String url,
      {bool? isLocal, String? mimeType}) async {
    fetched++;
    _told
      ..add(const AudioEvent(
          eventType: AudioEventType.prepared, isPrepared: true))
      ..add(const AudioEvent(
          eventType: AudioEventType.duration, duration: Duration(seconds: 95)));
  }

  @override
  Future<void> resume(String playerId) async => asked.add('resume');

  @override
  Future<void> pause(String playerId) async => asked.add('pause');

  @override
  Future<int?> getDuration(String playerId) async => 95000;

  @override
  Future<int?> getCurrentPosition(String playerId) async => 4000;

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

class _Papers extends PdfViewerPlatform {
  @override
  Future<String?> initializePdfRenderer(
          Uint8List documentBytes, String documentID,
          [String? password]) async =>
      '1';

  @override
  Future<List<dynamic>?> getPagesWidth(String documentID) async =>
      <double>[595];

  @override
  Future<List<dynamic>?> getPagesHeight(String documentID) async =>
      <double>[842];

  @override
  Future<Uint8List?> getPage(
          int pageNumber, int width, int height, String documentID) async =>
      null;

  @override
  Future<Uint8List?> getTileImage(int pageNumber, double scale, double x,
          double y, double width, double height, String documentID) async =>
      null;

  @override
  Future<void> closeDocument(String documentID) async {}
}
