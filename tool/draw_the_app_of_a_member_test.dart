// The file and the cache of the pictures are named by the package that draws them, and only this drawing needs them.
// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:file/file.dart' as f;
import 'package:file/local.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/member_shell_screen.dart';

import '../test/member/support/a_server_with_members.dart';
import '../test/member/support/the_app_of_a_member.dart';

/// Draws the pages of somebody who looks after a page of the shop, over the answers their tests are given; no server is asked.
///
///     LOOK=dark LANGUAGE=en PICTURES=/some/folder PHOTOS=/a/folder flutter test tool/draw_the_app_of_a_member_test.dart
///
/// PHOTOS holds the pictures by the names the answers give them. `TALL=2000` draws a whole page at once, `WIDE=360` a narrow one.
final Map<String, String> _asked = Platform.environment;

class _PhotosOfAFolder extends Fake implements BaseCacheManager {
  _PhotosOfAFolder(this.folder);

  final String folder;

  @override
  Stream<FileResponse> getFileStream(String url,
      {String? key, Map<String, String>? headers, bool? withProgress}) async* {
    final f.File photo = const LocalFileSystem()
        .file('$folder/${Uri.parse(url).pathSegments.last}');
    yield FileInfo(photo, FileSource.Cache, DateTime(2100), url);
  }
}

Future<void> _loadTheFontsOfTheApp() async {
  final List<dynamic> families =
      json.decode(await rootBundle.loadString('FontManifest.json'))
          as List<dynamic>;
  for (final dynamic family in families) {
    final FontLoader loader = FontLoader(family['family'] as String);
    for (final dynamic font in family['fonts'] as List<dynamic>) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  final String language = _asked['LANGUAGE'] ?? 'ar';
  final Brightness light =
      _asked['LOOK'] == 'dark' ? Brightness.dark : Brightness.light;
  final Size phone = Size(double.parse(_asked['WIDE'] ?? '390'),
      double.parse(_asked['TALL'] ?? '844'));

  setUpAll(() async {
    WidgetsApp.debugAllowBannerOverride = false;
    await _loadTheFontsOfTheApp();
    if (_asked['PHOTOS'] case final String folder) {
      CachedNetworkImageProvider.defaultCacheManager = _PhotosOfAFolder(folder);
    }
  });

  AServerWithMembers server() => AServerWithMembers(
      page: aPage(
          state: 'draft',
          written: <String>['النصوص', 'المنتجات'],
          parts: <String, bool>{'advice': true}))
    ..answers['GET advice'] = (200, theAdvice())
    ..answers['GET goods'] = (200, theGoods())
    ..answers['GET links'] = (200, theLinks())
    ..answers['GET earnings'] = (200, theEarnings())
    ..answers['GET look'] = (200, _theLook)
    ..answers['GET page/changes'] = (200, _theChanges)
    ..answers['GET goods/find'] = (
      200,
      <String, Object?>{
        'goods': <Object?>[
          for (final Object? list in theGoods()['lists']! as List<Object?>)
            ...(list! as Map<String, Object?>)['products']! as List<Object?>,
          <String, Object?>{
            'id': 505,
            'name': 'تونر ماء الورد 200 مل',
            'picture': 'https://shop.example.test/pictures/two.png'
          },
        ],
      }
    );

  Future<void> keep(WidgetTester tester, String name) async {
    for (int turn = 0; turn < 16; turn++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 120)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.takeException(), isNull);
    // A test draws a shadow as a hard line; the picture wants the soft one of a phone.
    debugDisableShadows = false;
    void paintAgain(RenderObject object) {
      object.markNeedsPaint();
      object.visitChildren(paintAgain);
    }

    paintAgain(tester.binding.renderViews.first);
    await tester.pump();
    final OffsetLayer layer =
        tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final ui.Image picture =
          await layer.toImage(Offset.zero & phone, pixelRatio: 2);
      final ByteData? bytes =
          await picture.toByteData(format: ui.ImageByteFormat.png);
      File('${_asked['PICTURES'] ?? 'build/pictures'}/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    debugDisableShadows = true;
    await tester.pump(const Duration(seconds: 6));
  }

  Future<void> open(WidgetTester tester, Widget page,
      {bool isSignedIn = true, int place = 0}) async {
    final TheAppOfAMember app = await TheAppOfAMember.start(tester,
        server: server(),
        token: isSignedIn ? 'kept' : null,
        size: phone,
        language: language);
    await app.open(tester, page, language: language, light: light);
    if (place > 0) {
      tester
          .widget<LavkooNavBarWidget>(find.byType(LavkooNavBarWidget))
          .onTap(place);
      await TheAppOfAMember.settle(tester);
    }
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await TheAppOfAMember.settle(tester);
  }

  testWidgets('signing in', (WidgetTester tester) async {
    await open(tester, const AuthScreen(), isSignedIn: false);
    await tester.enterText(find.byType(TextField).at(0), 'layan@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'a-long-password');
    FocusManager.instance.primaryFocus?.unfocus();
    await TheAppOfAMember.settle(tester);
    await keep(tester, '01-sign-in');
  });

  testWidgets('asked again', (WidgetTester tester) async {
    await open(tester, const AuthScreen(why: 'member_sign_in_is_over'),
        isSignedIn: false);
    await keep(tester, '02-sign-in-is-over');
  });

  testWidgets('my page', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen());
    await keep(tester, '03-my-page');
  });

  testWidgets('words and pictures', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen());
    await tap(tester, find.byIcon(Icons.edit_outlined));
    await keep(tester, '04-words-and-pictures');
  });

  testWidgets('the look', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen());
    await tap(tester, find.byIcon(Icons.palette_outlined));
    await keep(tester, '05-look');
  });

  testWidgets('what changes', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen());
    await tap(tester, find.byType(OutlinedButton).first);
    await keep(tester, '06-what-changes');
  });

  testWidgets('settings', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen());
    await tap(tester, find.byIcon(Icons.settings_outlined));
    await keep(tester, '07-settings');
  });

  testWidgets('products', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen(), place: 1);
    await keep(tester, '08-products');
    await tap(tester, find.textContaining('روتيني الصباحي'));
    await keep(tester, '09-one-list');
    await tap(tester, find.byIcon(Icons.add_rounded).last);
    await keep(tester, '10-find-a-product');
  });

  testWidgets('links', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen(), place: 2);
    await keep(tester, '11-links');
    await tap(tester, find.byIcon(Icons.add_rounded).last);
    await keep(tester, '12-new-link');
  });

  testWidgets('earnings', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen(), place: 3);
    await keep(tester, '13-earnings');
  });

  testWidgets('advice', (WidgetTester tester) async {
    await open(tester, const MemberShellScreen());
    await tester.scrollUntilVisible(
        find.byIcon(Icons.lightbulb_outline_rounded), 200,
        scrollable: find.byType(Scrollable).hitTestable().first);
    await TheAppOfAMember.settle(tester);
    await keep(tester, '14-my-page-below');
    await tap(tester, find.byIcon(Icons.lightbulb_outline_rounded));
    await keep(tester, '15-advice');
  });
}

const Map<String, Object?> _theLook = <String, Object?>{
  'settings': <Object?>[
    <String, Object?>{
      'key': 'look.shape',
      'name': 'شكل الصورة',
      'value': 'round',
      'as_the_shop_has_it': 'قوس',
      'choices': <Object?>[
        <String, Object?>{'value': 'arch', 'name': 'قوس'},
        <String, Object?>{'value': 'round', 'name': 'دائرة'},
      ],
    },
    <String, Object?>{
      'key': 'look.colours',
      'name': 'الألوان',
      'value': null,
      'as_the_shop_has_it': 'ألوان المتجر',
      'choices': <Object?>[
        <String, Object?>{'value': 'shop', 'name': 'ألوان المتجر'},
        <String, Object?>{'value': 'rose', 'name': 'وردي'},
      ],
    },
    <String, Object?>{
      'key': 'look.name_size',
      'name': 'حجم الاسم',
      'value': '110',
      'as_the_shop_has_it': '100',
      'least': 85,
      'most': 125,
      'of_the_shop': 100,
    },
  ],
};

final Map<String, Object?> _theChanges = <String, Object?>{
  'words': <Object?>[
    <String, Object?>{
      'language': 'العربية',
      'field': 'سطر عنك',
      'now': 'أكتب عن العناية بالبشرة',
      'then': 'أجرّب منتجات العناية بالبشرة الجافة وأكتب عنها بصدق',
    },
  ],
  'pictures': <Object?>[
    <String, Object?>{
      'place': 'cover',
      'label': 'صورة أعلى الصفحة',
      'now': null,
      'then': 'https://shop.example.test/pictures/cover.png',
    },
  ],
  'look': <Object?>[],
  'goods': <Object?>[
    <String, Object?>{
      'title': 'روتيني الصباحي للبشرة الجافة',
      'state': 'changed',
      'is_shown': true,
      'products': <Object?>[
        <String, Object?>{
          'name': 'سيروم حمض الهيالورونيك 30 مل',
          'picture': 'https://shop.example.test/pictures/two.png',
          'is_new': true,
          'says': 'خفيف ولا يترك أثرًا لزجًا',
          'said': null,
        },
      ],
      'gone': <Object?>['واقي شمس خفيف بعامل حماية 50'],
    },
  ],
};
