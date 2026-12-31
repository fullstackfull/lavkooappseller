import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/names_of_the_months.dart';

/// What the server would answer with 200 and [data].
ApiResponse answered(Object data) => ApiResponse.withSuccess(Response<Object>(
    requestOptions: RequestOptions(path: '/'), statusCode: 200, data: data));

/// Opens [page] with the app's own words in [locale] and waits until the word file has been read.
Future<void> openWithWords(WidgetTester tester, Widget page,
    {Locale locale = const Locale('ar', 'SA'),
    List<SingleChildWidget> providers = const <SingleChildWidget>[],
    ThemeData? theme,
    TransitionBuilder? builder}) async {
  rootBundle.clear();
  final String? before = Intl.defaultLocale;
  Intl.defaultLocale = locale.languageCode;
  DateFormat.useNativeDigitsByDefaultFor(locale.languageCode, false);
  addTearDown(() => Intl.defaultLocale = before);

  final Widget app = MaterialApp(
    navigatorKey: navigatorKey,
    theme: theme,
    builder: builder,
    locale: locale,
    supportedLocales: <Locale>[locale],
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalization.delegate,
      NamesOfTheMonths.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: KeyedSubtree(key: const ValueKey<String>('page'), child: page),
  );
  await tester.pumpWidget(providers.isEmpty
      ? app
      : MultiProvider(providers: providers, child: app));

  for (int turn = 0;
      turn < 50 &&
          find.byKey(const ValueKey<String>('page')).evaluate().isEmpty;
      turn++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 700));
}
