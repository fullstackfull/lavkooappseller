import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

/// Shows one part of the kit on a page of its own, which is read from the right in Arabic.
Future<void> showPart(
  WidgetTester tester,
  Widget part, {
  String language = 'en',
  Brightness brightness = Brightness.dark,
  bool isStill = false,
  double width = 390,
  double height = 844,
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
  LavkooType.readIn(language);

  await tester.pumpWidget(MaterialApp(
    theme: lavkooTheme(brightness, languageCode: language),
    locale: Locale(language),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (BuildContext context, Widget? page) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
          disableAnimations: isStill, textScaler: TextScaler.linear(textScale)),
      child: page!,
    ),
    home: Scaffold(body: Center(child: part)),
  ));
}

/// What the hand has felt since this was called, one word for each time.
List<String> feltSince(WidgetTester tester) {
  final List<String> felt = <String>[];
  final TestDefaultBinaryMessenger messenger =
      tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform,
      (MethodCall call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      felt.add('${call.arguments}'.split('.').last);
    }
    return null;
  });
  addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null));

  return felt;
}
