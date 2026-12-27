import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_ground.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

import 'kit/kit_specimen.dart';

/// Draws every part of the kit on one long page, by day and by night, in Arabic and in English, without
/// a server. The figures on it are specimens and are nowhere in the app.
///
///     PICTURES=/some/folder flutter test tool/draw_the_kit_test.dart
void main() {
  final Map<String, String> asked = Platform.environment;
  const Size phone = Size(392, 5200);

  setUpAll(() async {
    for (final dynamic family
        in json.decode(await rootBundle.loadString('FontManifest.json'))
            as List<dynamic>) {
      final FontLoader loader = FontLoader(family['family'] as String);
      for (final dynamic font in family['fonts'] as List<dynamic>) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });

  for (final Brightness light in Brightness.values) {
    for (final String language in <String>['ar', 'en']) {
      testWidgets('${light.name} $language', (WidgetTester tester) async {
        tester.view
          ..physicalSize = phone * 2
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        LavkooType.readIn(language);
        debugDisableShadows = false;

        await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: lavkooTheme(light, languageCode: language),
          locale: Locale(language),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const LavkooGroundWidget(child: KitSpecimen()),
        ));
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 600)));
        await tester.pumpAndSettle();

        final OffsetLayer layer =
            tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        await tester.runAsync(() async {
          final ui.Image picture = await layer.toImage(Offset.zero & phone * 2);
          final ByteData? bytes =
              await picture.toByteData(format: ui.ImageByteFormat.png);
          File(
              '${asked['PICTURES'] ?? 'build/pictures'}/kit-${light.name}-$language.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
        });
        debugDisableShadows = true;
      });
    }
  }
}
