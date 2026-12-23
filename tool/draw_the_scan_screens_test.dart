import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/product_scan_refusal_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/ambiguous_code_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_no_product_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

import '../test/pos_scan/support/harness.dart';

/// Draws the point-of-sale scan screens in Arabic, for the native reader who has to approve their words.
///
/// It is not a test of anything and `flutter test` does not run it, because it stands outside `test/`. By hand:
///
///     SCAN_PICTURES=/some/folder flutter test tool/draw_the_scan_screens_test.dart
///
/// Six pictures: three screens on a phone of 320x640, at the usual text size and at twice that size.
const Size _smallPhone = Size(320, 640);

const List<ScanCandidateModel> _everyCountry = <ScanCandidateModel>[
  ScanCandidateModel(id: 1, name: 'سيروم الورد 30 مل', country: 'SA'),
  ScanCandidateModel(id: 2, name: 'سيروم الورد 30 مل', country: 'AE'),
  ScanCandidateModel(id: 3, name: 'سيروم الورد 30 مل', country: 'KW'),
  ScanCandidateModel(id: 4, name: 'سيروم الورد 30 مل', country: 'QA'),
  ScanCandidateModel(id: 5, name: 'سيروم الورد 30 مل', country: 'BH'),
  ScanCandidateModel(id: 6, name: 'سيروم الورد 30 مل', country: 'OM'),
];

const List<ScanCandidateModel> _oneCountry = <ScanCandidateModel>[
  ScanCandidateModel(id: 1, name: 'سيروم الورد 30 مل', country: 'SA'),
  ScanCandidateModel(id: 2, name: 'سيروم الورد 50 مل', country: 'SA'),
];

/// The test engine draws every letter as a box until the app's own fonts are given to it.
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

Future<void> _keep(WidgetTester tester, String name) async {
  final String folder =
      Platform.environment['SCAN_PICTURES'] ?? 'build/scan-pictures';
  final RenderRepaintBoundary screen =
      tester.renderObject(find.byKey(const ValueKey<String>('screen')));

  await tester.runAsync(() async {
    final ui.Image picture = await screen.toImage(pixelRatio: 2);
    final ByteData? bytes =
        await picture.toByteData(format: ui.ImageByteFormat.png);
    File('$folder/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadTheFontsOfTheApp);

  final Map<String, void Function(BuildContext)> screens =
      <String, void Function(BuildContext)>{
    'choose-a-country': (BuildContext context) => showAmbiguousCodeSheet(
          context: context,
          candidates: _everyCountry,
          canChooseCountry: true,
          onCountryChosen: (_) {},
          onOpenProductList: () {},
        ),
    'open-the-list': (BuildContext context) => showAmbiguousCodeSheet(
          context: context,
          candidates: _oneCountry,
          canChooseCountry: false,
          onCountryChosen: (_) {},
          onOpenProductList: () {},
        ),
    'empty-till-and-refused-market': (BuildContext context) =>
        showCustomSnackBarWidget(
          getTranslated('scan_market_unavailable', context),
          context,
          sanckBarType: SnackBarType.error,
        ),
  };

  for (final MapEntry<String, void Function(BuildContext)> screen
      in screens.entries) {
    for (final double textScale in <double>[1, 2]) {
      testWidgets('${screen.key} at ${textScale}x',
          (WidgetTester tester) async {
        PosScanHarness.useScreen(tester, _smallPhone);
        final Widget app = await PosScanHarness.app(
          tester,
          locale: PosScanHarness.arabic,
          textScale: textScale,
          home: const Scaffold(body: PosNoProductWidget()),
        );
        await tester.pumpWidget(RepaintBoundary(
          key: const ValueKey<String>('screen'),
          child: ColoredBox(color: Colors.white, child: app),
        ));
        await tester.pumpAndSettle();

        screen.value(tester.element(find.byType(PosNoProductWidget)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // The icons of the app are files, which a widget test does not wait for.
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump();

        expect(tester.takeException(), isNull);
        await _keep(tester, '${screen.key}-${textScale.toInt()}x');
        await tester.pumpAndSettle(const Duration(seconds: 1));
      });
    }
  }
}
