import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:dio/dio.dart' show Interceptor;
import 'package:file_picker/file_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/cookies_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'a_phone_of_the_tests.dart';
import 'an_explorer.dart';
import 'served_world.dart';

/// What a round is told from outside: `ROUND` (its name), `OUT` (the folder it writes to), `EMAIL` and `PASSWORD` of the shop, and, when wanted,
/// `APP_LANGUAGE`, `DARK=1`, `PHONE=360x640`.
String told(String name, [String otherwise = '']) =>
    Platform.environment[name] ?? otherwise;

/// The whole app of a shop, opened on this computer against a test world and signed in, in the hands of an explorer.
class ARound {
  ARound(this.tester, this.explorer);

  final WidgetTester tester;
  final AnExplorer explorer;

  String word(String key) =>
      getTranslated(key, app.navigatorKey.currentContext!) ?? key;

  static void run(String name, Future<void> Function(ARound round) walk,
      {bool isSignedIn = true, int minutes = 100}) {
    final LiveTestWidgetsFlutterBinding binding =
        LiveTestWidgetsFlutterBinding()
          ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

    testWidgets(name, (WidgetTester tester) async {
      expect(AppConstants.baseUrl, ServedWorld.address,
          reason: 'the app is built for the shop it is tried in');
      final List<int> phone =
          told('PHONE', '415x900').split('x').map(int.parse).toList();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(phone[0].toDouble(), phone[1].toDouble());
      addTearDown(tester.view.reset);
      await binding.setSurfaceSize(tester.view.physicalSize);
      HttpOverrides.global = OnlyThisMachine();
      final Directory files = await beAPhone(binding);
      _handOverPictures(binding, files);
      final String language = told('APP_LANGUAGE', 'ar');
      SharedPreferences.setMockInitialValues(<String, Object>{
        AppConstants.languageCode: language,
        AppConstants.countryCode: language == 'ar' ? 'SY' : 'US',
        if (told('DARK') == '1') AppConstants.theme: true,
      });
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      await Firebase.initializeApp();

      final Map<String, dynamic> words =
          jsonDecode(File('assets/language/$language.json').readAsStringSync())
              as Map<String, dynamic>;
      final AnExplorer explorer = AnExplorer(
          tester, Directory(told('OUT'))..createSync(recursive: true),
          round: told('ROUND', 'round'),
          words: words.values
              .whereType<String>()
              .where((String word) => word.length < 40)
              .toSet());
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('PonnamKarthik/fluttertoast'),
          (MethodCall call) async {
        if (call.method == 'showToast') {
          explorer.toasts
              .add('${(call.arguments as Map<Object?, Object?>)['msg']}');
        }
        return true;
      });
      UrlLauncherPlatform.instance = _TheOtherApps(explorer);
      _fetchWhatIsDownloaded(binding, explorer);
      _holdACodeBeforeTheCamera(binding);
      explorer.never.addAll(<String>[
        'logout',
        'sign_out',
        'delete_account',
        'delete_my_account'
      ].map((String key) => '${words[key]}'));
      final ARound round = ARound(tester, explorer);
      final void Function(FlutterErrorDetails)? ofTheTest =
          FlutterError.onError;
      final ErrorCallback? unseen = PlatformDispatcher.instance.onError;
      try {
        await http.runWithClient(() async {
          await round.open();
          if (isSignedIn) {
            await round.signIn();
          }
          await walk(round);
        }, explorer.listeningClient);
        explorer
            .write(<String, Object?>{'round': explorer.round, 'done': true});
      } finally {
        FlutterError.onError = ofTheTest;
        PlatformDispatcher.instance.onError = unseen;
      }
    }, timeout: Timeout(Duration(minutes: minutes)));
  }

  /// The downloader of the phone: it fetches what it is given with the headers it is given, and keeps nothing.
  static void _fetchWhatIsDownloaded(
      LiveTestWidgetsFlutterBinding binding, AnExplorer explorer) {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('vn.hunghd/downloader'), (MethodCall call) async {
      if (call.method != 'enqueue') return null;
      final Map<Object?, Object?> wanted =
          call.arguments as Map<Object?, Object?>;
      final HttpClientRequest request =
          await HttpClient().getUrl(Uri.parse('${wanted['url']}'));
      (jsonDecode('${wanted['headers']}') as Map<String, dynamic>).forEach(
          (String name, dynamic value) => request.headers.set(name, '$value'));
      final HttpClientResponse answer = await request.close();
      final int length = await answer.fold<int>(
          0, (int sum, List<int> part) => sum + part.length);
      explorer.asked.add(<String, Object?>{
        'method': 'DOWNLOADS',
        'path': '${request.uri.path} ($length bytes)',
        'status': answer.statusCode
      });

      return answer.statusCode == 200 ? 'download' : null;
    });
  }

  /// What the camera of the phone reads next, as the scanner's own answer: the text of the code and nothing else.
  static String underTheCamera = '';

  static void _holdACodeBeforeTheCamera(LiveTestWidgetsFlutterBinding binding) {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('de.mintware.barcode_scan'),
        (MethodCall call) async {
      if (call.method != 'scan') return false;
      final List<int> code = utf8.encode(underTheCamera);

      return Uint8List.fromList(<int>[0x12, code.length, ...code]);
    });
  }

  /// A picture and a file of the phone, for whoever is asked to choose one.
  static void _handOverPictures(
      LiveTestWidgetsFlutterBinding binding, Directory files) {
    final File picture = File('${files.path}/picture.png')
      ..writeAsBytesSync(File(told('PICTURE')).readAsBytesSync());
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/image_picker'),
        (MethodCall call) async => call.method.startsWith('pickMulti')
            ? <String>[picture.path]
            : picture.path);
    final File paper = File('${files.path}/paper.pdf')
      ..writeAsStringSync(
          '%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n'
          '3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 72 72]>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF\n');
    FilePicker.platform = _FilesOfThePhone(paper: paper, picture: picture);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('open_file'),
        (MethodCall _) async => '{"type":0,"message":"done"}');
  }

  Future<void> open() async {
    await app.main();
    for (int past = 0;
        past < 200 &&
            !(GetIt.instance.isRegistered<DioClient>() &&
                app.navigatorKey.currentContext != null);
        past++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    explorer.takeTheErrors();
    if (told('SPLASH') == '1') {
      await explorer.pump(900);
      await explorer.photograph('splash');
    }
    GetIt.instance<DioClient>()
        .dio!
        .interceptors
        .removeWhere((Interceptor one) => one is LoggingInterceptor);
    explorer.listenTo(GetIt.instance<DioClient>().dio!);
    if (GetIt.instance.isRegistered<PlatformAdminApiClient>()) {
      explorer.listenTo(GetIt.instance<PlatformAdminApiClient>().dio);
    }
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      explorer.thrown.add('$error'.split('\n').first);
      return true;
    };
    await explorer.settle();
  }

  Future<void> see(Finder wanted, {int atLeast = 1, int seconds = 40}) async {
    final Stopwatch watch = Stopwatch()..start();
    while (wanted.evaluate().length < atLeast) {
      if (watch.elapsed.inSeconds >= seconds) {
        await explorer.photograph('missing');
        fail(
            'Not on screen: $wanted\nWhat is: ${explorer.written.take(60).join(' | ')}\nThrown: ${explorer.thrown.join(' | ')}\nAsked: ${explorer.asked}');
      }
      await explorer.pump();
    }
  }

  Future<void> tap(Finder wanted,
      {bool isLast = true, int seconds = 40}) async {
    await see(wanted, seconds: seconds);
    await explorer.hearItOut();
    final Finder one = isLast ? wanted.last : wanted.first;
    await Scrollable.ensureVisible(one.evaluate().first, alignment: 0.4);
    await explorer.pump(300);
    await tester.tap(isLast ? wanted.last : wanted.first, warnIfMissed: false);
    await explorer.pump(200);
    await explorer.settle();
  }

  Future<void> tapOn(Finder one) async {
    try {
      await Scrollable.ensureVisible(one.evaluate().first, alignment: 0.4);
    } catch (_) {/* it stands in nothing that scrolls */}
    await explorer.pump(300);
    await tester.tap(one, warnIfMissed: false);
    await explorer.pump(300);
    await explorer.settle();
  }

  Future<void> type(Finder fields, String text, {int at = 0}) async {
    await see(fields, atLeast: at + 1);
    final Finder field = fields.at(at);
    await Scrollable.ensureVisible(field.evaluate().first, alignment: 0.4);
    await explorer.pump(200);
    await tester.enterText(field, text);
    await explorer.pump(300);
  }

  Future<void> signIn({String? email, String? password}) async {
    await see(find.byType(TextField));
    await explorer.pump(1500);
    await type(find.byType(TextField), email ?? told('EMAIL'));
    await type(find.byType(TextField), password ?? told('PASSWORD'), at: 1);
    await tap(find.text(word('login')));
    await see(find.byType(DashboardScreen));
    await explorer.settle(most: 20000);
    await closeTheNotice();
  }

  Future<void> closeTheNotice() async {
    final Finder close = find.descendant(
        of: find.byType(CookiesWidget), matching: find.byType(InkWell));
    if (close.evaluate().isNotEmpty) {
      await tester.ensureVisible(close.first);
      await tester.pump();
      await tester.tap(close.first, warnIfMissed: false);
      await explorer.pump(1000);
    }
  }

  /// Back to the first page of the app, whatever is open.
  Future<void> home() async {
    if (find.byType(LoginScreen).evaluate().isNotEmpty) {
      await signIn();
    }
    app.navigatorKey.currentState!
        .popUntil((Route<dynamic> route) => route.isFirst);
    await explorer.settle();
  }

  Future<void> tab(String key) => tap(find.text(word(key)));

  /// Opens an entry of «More» by its word.
  Future<void> entry(String key) async {
    await home();
    await tab('more');
    final Finder wanted = find.text(word(key));
    await explorer.scrollTo(wanted);
    await tap(wanted, seconds: 3);
  }
}

/// The browser, the telephone and the mailbox of the phone: they open nothing, and say what they were handed.
class _TheOtherApps extends UrlLauncherPlatform {
  _TheOtherApps(this._explorer);

  final AnExplorer _explorer;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    _explorer.asked
        .add(<String, Object?>{'method': 'OPENS', 'path': url, 'status': 0});
    return true;
  }
}

/// The file chooser of the phone: a picture where a picture may be chosen, a paper anywhere else.
class _FilesOfThePhone extends FilePicker {
  _FilesOfThePhone({required this.paper, required this.picture});

  final File paper;
  final File picture;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    if (type == FileType.custom &&
        (allowedExtensions ?? const <String>[]).isEmpty)
      throw StateError('a phone opens no chooser for this');
    final bool isPaper = type == FileType.any ||
        (type == FileType.custom && !allowedExtensions!.contains('png'));
    final File chosen = isPaper ? paper : picture;

    return FilePickerResult(<PlatformFile>[
      PlatformFile(
          name: chosen.uri.pathSegments.last,
          path: chosen.path,
          size: chosen.lengthSync(),
          bytes: withData ? chosen.readAsBytesSync() : null,
          readStream: withReadStream ? chosen.openRead() : null),
    ]);
  }
}
