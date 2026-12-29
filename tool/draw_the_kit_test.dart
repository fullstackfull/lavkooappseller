import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_ground.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

import 'kit/kit_specimen.dart';
import 'kit/kit_specimen_more.dart';
import 'kit/kit_specimen_shapes.dart';
import 'kit/kit_specimen_ways.dart';

/// Draws every part of the kit on one long page, by day and by night, in Arabic and in English, without
/// a server. The figures on it are specimens and are nowhere in the app.
///
///     PICTURES=/some/folder flutter test tool/draw_the_kit_test.dart
void main() {
  final Map<String, String> asked = Platform.environment;
  const Size long = Size(392, 5200);
  const Size phone = Size(390, 844);
  final DateTime today = DateTime(2026, 12, 28);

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

  const Map<String, Widget> pages = <String, Widget>{
    'kit': KitSpecimen(),
    'more': KitSpecimenMore(),
    'shapes': KitSpecimenShapes(),
    'ways': KitSpecimenWays(),
  };
  final Map<String, void Function(BuildContext)> sheets =
      <String, void Function(BuildContext)>{
    'days': (BuildContext page) => pickLavkooDays(page,
        first: DateTime(2024),
        last: today,
        from: DateTime(2026, 12, 9),
        to: DateTime(2026, 12, 22)),
    'hour': (BuildContext page) =>
        pickLavkooHour(page, hour: const TimeOfDay(hour: 22, minute: 30)),
  };

  for (final Brightness light in Brightness.values) {
    for (final (String language, String page) in <(String, String)>[
      for (final String language in <String>['ar', 'en'])
        for (final String page in <String>[...pages.keys, ...sheets.keys])
          (language, page),
    ]) {
      testWidgets('$page ${light.name} $language', (WidgetTester tester) async {
        final void Function(BuildContext)? opens = sheets[page];
        final Size size = opens == null ? long : phone;
        tester.view
          ..physicalSize = size * 2
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        LavkooType.readIn(language);
        rootBundle.clear();
        debugDisableShadows = false;

        await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: lavkooTheme(light, languageCode: language),
          locale: Locale(language),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalization.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: LavkooGroundWidget(child: pages[page] ?? const SizedBox()),
        ));
        // Its words arrive first, then its pictures, then everything grows to its end.
        for (final Duration time in const <Duration>[
          Duration.zero,
          Duration.zero,
          Duration(seconds: 3),
        ]) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 600)));
          await tester.pump(time);
        }
        if (opens != null) {
          opens(tester.element(find.byType(LavkooGroundWidget)));
          await tester.pumpAndSettle();
        }

        final OffsetLayer layer =
            tester.binding.renderViews.first.debugLayer! as OffsetLayer;
        await tester.runAsync(() async {
          final ui.Image picture = await layer.toImage(Offset.zero & size * 2);
          final ByteData? bytes =
              await picture.toByteData(format: ui.ImageByteFormat.png);
          File(
              '${asked['PICTURES'] ?? 'build/pictures'}/$page-${light.name}-$language.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
        });
        debugDisableShadows = true;
      });
    }
  }
}
