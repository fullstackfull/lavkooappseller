import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// What the source of the platform admin shell must not contain, read from the
/// source itself.
///
/// A behaviour test proves that today's code does not do something. These prove
/// that the code has no way to: no import that could reach the seller's session,
/// no call that could log, store or send what it must not, and no helper that
/// could turn a count into money. A change that adds one fails here, in the
/// review, instead of surfacing in a log on somebody's phone.
void main() {
  final List<File> sources = Directory('lib/features/platform_admin')
      .listSync(recursive: true)
      .whereType<File>()
      .where((File file) => file.path.endsWith('.dart'))
      .toList()
    ..sort((File left, File right) => left.path.compareTo(right.path));

  /// The lines of every file with their number, comments left out, so that a
  /// sentence that says "never PriceConverter" is not mistaken for a use of it.
  final Map<String, List<(int, String)>> code = <String, List<(int, String)>>{
    for (final File file in sources)
      file.path: <(int, String)>[
        for (final (int index, String line) in file.readAsLinesSync().indexed)
          if (!line.trimLeft().startsWith('//'))
            (index + 1, line.replaceAll(RegExp(r'//.*$'), '')),
      ],
  };

  /// Every place a rule is broken, as `path:line`.
  List<String> offences(Pattern forbidden,
          {bool Function(String path)? except}) =>
      <String>[
        for (final MapEntry<String, List<(int, String)>> file in code.entries)
          if (except == null || !except(file.key))
            for (final (int, String) line in file.value)
              if (line.$2.contains(forbidden))
                '${file.key}:${line.$1}  ${line.$2.trim()}',
      ];

  test('the feature has sources to read, or every rule below proves nothing',
      () {
    expect(sources, isNotEmpty);
    expect(
        code.values.expand((List<(int, String)> lines) => lines), isNotEmpty);
  });

  group('the seller app', () {
    test(
        'has no way in: the seller client, its logger, its sign-in, its 401 handler and its saved credentials are not imported',
        () {
      expect(
        offences(RegExp(
            r'dio_client|DioClient|logging_interceptor|LoggingInterceptor|auth_controller|AuthController|auth_repository|AuthRepository|auth_service|api_checker|ApiChecker|secure_credential_store|SecureCredentialStore')),
        isEmpty,
      );
    });

    test(
        'imports only what a shared widget, a helper or the platform admin itself needs, and no seller screen, controller or repository',
        () {
      const List<String> allowed = <String>[
        'package:syriacosmeticsmanger/features/platform_admin/',
        'package:syriacosmeticsmanger/common/basewidgets/',
        'package:syriacosmeticsmanger/helper/amount_in_words.dart',
        'package:syriacosmeticsmanger/helper/counted.dart',
        'package:syriacosmeticsmanger/helper/date_converter.dart',
        'package:syriacosmeticsmanger/helper/day_names.dart',
        'package:syriacosmeticsmanger/helper/listed.dart',
        'package:syriacosmeticsmanger/helper/email_checker.dart',
        'package:syriacosmeticsmanger/features/reports/widgets/report_widgets.dart',
        'package:syriacosmeticsmanger/localization/',
        'package:syriacosmeticsmanger/theme/',
        'package:syriacosmeticsmanger/utill/',
      ];
      final List<String> foreign = <String>[
        for (final MapEntry<String, List<(int, String)>> file in code.entries)
          for (final (int, String) line in file.value)
            if (RegExp(r'''^\s*import\s+['"]package:syriacosmeticsmanger/''')
                    .hasMatch(line.$2) &&
                !allowed.any((String prefix) => line.$2.contains("'$prefix")))
              '${file.key}:${line.$1}  ${line.$2.trim()}',
      ];

      expect(foreign, isEmpty);
    });

    test(
        'knows no seller route, no seller key, no seller header and no storefront',
        () {
      expect(
          offences(RegExp(
              r'/api/v1|/api/v3|seller/|loginUri|AppConstants\.(token|userPassword|userEmail|userNumber|sellerUri|storefront)')),
          isEmpty);
      expect(
          offences(RegExp(
              r'X-Storefront|X-localization|X-App-Version|storefront_country',
              caseSensitive: false)),
          isEmpty);
      expect(offences(RegExp(r'''['"]lang['"]''')), isEmpty);
    });
  });

  group('the second step of the sign-in', () {
    /// The only files that may know what the server gave for the second step: the model that reads it, the layers that carry it and the controller that holds it.
    bool mayKnowTheChallenge(String path) => <String>[
          'platform_admin_mfa_models.dart',
          'platform_admin_session_models.dart',
          'platform_admin_repository.dart',
          'platform_admin_repository_interface.dart',
          'platform_admin_service.dart',
          'platform_admin_service_interface.dart',
          'platform_admin_controller.dart',
        ].any(path.endsWith);

    test(
        'the challenge is named only where it is read, carried and held, and in no screen, text, store or failure',
        () {
      // The name of an action of the audit log, auth.mfa_challenge, is a line of the log and not the secret.
      expect(
          offences(RegExp(r'(?<!mfa_)[cC]hallenge'),
              except: mayKnowTheChallenge),
          isEmpty);
    });

    /// `.settings` is matched only where it can be a ROUTE's settings, and not
    /// wherever the word appears.
    ///
    /// It used to be a bare `\.settings\b`, which was enough until a feature
    /// arrived whose subject is settings: L2-5 gives a market a page of
    /// operational settings, and `required this.settings` on that page's model
    /// and `page.settings.map(...)` on its screen are a field and a field's use,
    /// not a route's payload. The rule stayed red on both for six commits.
    ///
    /// What it asks for now is the route itself: `settingsOf(`, the settings of
    /// a `ModalRoute.of(...)`, or the settings of anything whose name holds
    /// `route`. That is narrower in one way and WIDER in two: `settingsOf(` is
    /// the modern spelling of this read and the bare `\.settings\b` never
    /// mentioned it, and an alias such as `adminRoute.settings` is now named
    /// where before only the dot was. A route's payload reached through a
    /// variable of some other name still has to spell `arguments` to be read,
    /// which is the first alternative of this same pattern.
    test(
        'nothing the shell holds is carried by a route: no argument, no named route, no route settings',
        () {
      expect(
          offences(RegExp(
              r'\barguments\b|RouteSettings|settingsOf\(|ModalRoute\.of\([^)]*\)[!?]*\.settings'
              r'|\b[A-Za-z_]*[Rr]oute[A-Za-z_]*[!?]*\.settings\b'
              r'|pushNamed|pushReplacementNamed|onGenerateRoute|routeName')),
          isEmpty);
    });

    test(
        'the token store keeps the session, and has no word for the second step',
        () {
      final String store = File(
              'lib/features/platform_admin/domain/repositories/platform_admin_token_store.dart')
          .readAsStringSync();

      expect(
          store,
          isNot(contains(RegExp(
              r'[cC]hallenge|[Mm]fa|[Rr]ecovery|SecondFactor|\bcode\b'))));
      expect(
          RegExp(r'jsonEncode\(<String, Object\?>\{([^}]*)\}\)')
              .firstMatch(store)!
              .group(1)!
              .trim(),
          "'token': session.token,\n            'expires_at': session.expiresAt?.toUtc().toIso8601String(),");
    });

    /// Every file of the shell with a field an admin types a second factor into: the second step of the sign-in, and
    /// the step-up the export asks for. The rules below are read from each of them, and the list is held to the source
    /// itself by the test under it, so a third such field cannot be added without being held to them too.
    const List<String> codeFields = <String>[
      'lib/features/platform_admin/screens/platform_admin_second_factor_screen.dart',
      'lib/features/platform_admin/widgets/platform_admin_step_up_dialog.dart',
    ];

    test(
        'the fields an admin types a code into are the two the rules below are read from, and no others',
        () {
      final RegExp readsATypedCode =
          RegExp(r'PlatformSecondFactorInput\.(code|recoveryCode)\(');
      final List<String> reading = <String>[
        for (final MapEntry<String, List<(int, String)>> file in code.entries)
          if (file.value
              .any(((int, String) line) => line.$2.contains(readsATypedCode)))
            file.key,
      ]..sort();

      expect(reading, codeFields);
    });

    test(
        'no field of the shell takes part in autofill, and a code field corrects, suggests and remembers nothing',
        () {
      expect(
          offences(RegExp(
              r'autofillHints\s*:|AutofillGroup|AutofillHints\.|autofillConfiguration')),
          isEmpty);

      for (final String path in codeFields) {
        final String source = File(path).readAsStringSync();
        expect(source, contains('autocorrect: false'), reason: path);
        expect(source, contains('enableSuggestions: false'), reason: path);
        expect(source, contains('enableIMEPersonalizedLearning: false'),
            reason: path);
      }
    });

    test(
        'what is typed is emptied when the screen is left, and the one timer of the shell is cancelled with its screen',
        () {
      for (final String path in codeFields) {
        expect(
            RegExp(r'void dispose\(\) \{[^}]*_code\.clear\(\);')
                .hasMatch(File(path).readAsStringSync()),
            isTrue,
            reason: path);
      }

      final String screen = File(
              'lib/features/platform_admin/screens/platform_admin_second_factor_screen.dart')
          .readAsStringSync();

      expect(
          RegExp(r'void dispose\(\) \{[^}]*_timer\?\.cancel\(\);[^}]*_code\.clear\(\);')
              .hasMatch(screen),
          isTrue);
      expect(
          offences(RegExp(r'\bTimer\b'),
              except: (String path) =>
                  path.endsWith('platform_admin_second_factor_screen.dart')),
          isEmpty);
    });
  });

  group('the rest of the app', () {
    test(
        'reaches the shell through three files only: the registration of its objects, the entry on the login screen and the opening of a push',
        () {
      final List<String> reaching = <String>[
        for (final FileSystemEntity entity
            in Directory('lib').listSync(recursive: true))
          if (entity is File &&
              entity.path.endsWith('.dart') &&
              !entity.path.startsWith('lib/features/platform_admin/') &&
              entity.readAsStringSync().contains('features/platform_admin/'))
            entity.path,
      ]..sort();

      // The third is the seller's own push handler. A push of the platform arrives there with the shop's, and handing
      // it to the shell is how it is kept from being opened as one of theirs.
      expect(reaching, <String>[
        'lib/di_container.dart',
        'lib/features/auth/screens/login_screen.dart',
        'lib/notification/my_notification.dart',
      ]);
    });

    test(
        'and the one shared widget the shell asks more of keeps what it did for everyone else',
        () {
      final String field =
          File('lib/common/basewidgets/textfeild/custom_text_feild_widget.dart')
              .readAsStringSync();

      expect(field, contains('this.autocorrect = true,'));
      expect(field, contains('this.enableSuggestions = true,'));
      expect(field, contains('this.enableIMEPersonalizedLearning = true,'));
    });
  });

  group('what leaves the phone, and what stays on it', () {
    test(
        'nothing prints and nothing logs: not a print, not a debugPrint, not a logger',
        () {
      expect(
          offences(RegExp(
              r'\bprint\(|debugPrint|dart:developer|\blog\(|Logger|LogInterceptor|debugDumpApp')),
          isEmpty);
    });

    test(
        'the preferences are not used to store anything, and are read only to learn the language',
        () {
      expect(
          offences(RegExp(r'SharedPreferences|shared_preferences'),
              except: (String path) =>
                  path.endsWith('platform_admin_dependencies.dart')),
          isEmpty);
      expect(
          offences(
              RegExp(
                  r'\.(setString|setBool|setInt|setDouble|setStringList|remove|clear|reload)\('),
              except: (String path) =>
                  !path.endsWith('platform_admin_dependencies.dart')),
          isEmpty);
    });

    test('no database, no file and no other copy on disk', () {
      expect(
          offences(RegExp(
              r'drift|sqflite|\bsqlite|\bHive\b|isar|path_provider|dart:io|\bFile\(|\bDirectory\(|getApplicationDocuments|getTemporaryDirectory')),
          isEmpty);
    });

    test(
        'the only secure storage is the token store, and it never clears more than its own key',
        () {
      expect(
          offences(RegExp(r'FlutterSecureStorage|flutter_secure_storage'),
              except: (String path) =>
                  path.endsWith('platform_admin_token_store.dart')),
          isEmpty);
      expect(offences(RegExp(r'deleteAll|readAll')), isEmpty);
    });

    test('no push topic, no analytics event and no crash report', () {
      expect(
          offences(RegExp(
              r'firebase|Firebase|subscribeToTopic|flutter_local_notifications|FlutterLocalNotifications|AppHealthReporter|Crashlytics|Analytics',
              caseSensitive: true)),
          isEmpty);
    });

    test(
        'no response is kept by the HTTP layer: the cache interceptors and the seller response cache are not used',
        () {
      expect(
          offences(RegExp(
              r'CacheInterceptor|CacheOptions|dio_cache|http_cache|DioCacheInterceptor',
              caseSensitive: false)),
          isEmpty);
    });
  });

  group('the market a read is bound to', () {
    /// The repositories rebuilt from the lines the rules above are read from, so a market named in a comment is never
    /// mistaken for a market the server is sent.
    final String repository = <String>[
      'platform_admin_repository.dart',
      'platform_admin_management_repository.dart',
      'platform_admin_theme_repository.dart',
      'platform_admin_commerce_repository.dart',
    ]
        .expand((String file) =>
            code['lib/features/platform_admin/domain/repositories/$file']!)
        .map(((int, String) line) => line.$2)
        .join('\n');

    /// One record per method of the repository that reaches the server: its name, the path it asks for, whether it
    /// DECLARES a market of its caller, and whether it SENDS one to the server. Read from the source, so a method
    /// added tomorrow is in it without anybody adding it.
    final List<({String method, String path, bool declares, bool sends})>
        calls = <({String method, String path, bool declares, bool sends})>[];

    for (final String chunk
        in repository.split(RegExp(r'\n  (?=Future<|@override)'))) {
      final RegExpMatch? path = RegExp(
              "(?:apiClient\\.\\w+|_one|_list|_write)\\(\\s*(?:\\w+ == null\\s*\\?\\s*)?'([^']+)'")
          .firstMatch(chunk);
      final RegExpMatch? method =
          RegExp(r'Future<[^(]*>\s+(\w+)\(').firstMatch(chunk);
      if (path == null || method == null) {
        continue;
      }

      calls.add((
        method: method.group(1)!,
        path: path.group(1)!,
        declares: chunk.contains('required String market'),
        sends: RegExp(r"'market': market|\bmarket: market|_pageOf\(market")
            .hasMatch(chunk),
      ));
    }

    /// Every call of the shell that asks for nothing a market scopes, and why.
    ///
    /// This is the other end of the wire from `WITHOUT_A_MARKET_PARAMETER` in the backend's
    /// `tests/Feature/PlatformAdmin/RoutesTest.php`. That test catches a ROUTE that reads market data and forgets
    /// `MarketSelector`; this one catches the CALL that asks for such data and names no market, which is the same
    /// mistake made from the phone. A drill-down added to either side without the other noticing fails here.
    const Map<String, String> sendNoMarket = <String, String>{
      'signIn':
          '/auth/login -- no grant exists yet for a market to come out of',
      'signInWithSecondFactor':
          '/auth/mfa -- the second step of that same sign-in',
      'stepUp':
          '/auth/step-up -- proving the person again, which belongs to the session and not to a market',
      'restore':
          '/me -- who the viewer is and which markets they may see, which is where the markets below come from',
      'profile': '/me -- the same read, asked for again',
      'signOut': '/auth/logout -- ending this session',
      'markets':
          '/markets -- the markets themselves, bounded by the grant rather than by a parameter',
      'sessions':
          "/sessions -- this admin's own sessions, which belong to a person and not to a market",
      'endSession': '/sessions/{id} -- ending one of them',
      'endOtherSessions': '/sessions -- ending the rest of them',
      'devices':
          "/devices -- this admin's own phones, for the reason the sessions are",
      'registerDevice':
          '/devices -- registering this phone; the server names its topics from the grant',
      'forgetDevice': '/devices/{id} -- forgetting one of them',
      'auditLogs':
          "/audit-logs -- the viewer's own actions, already bounded by the grant",
      // The calls whose market is the ROW'S and not the caller's. Each
      // names the row in its path and nothing else, and the server resolves that row against the live grant, which IS
      // the market check. A client that could name a market here could name another market's row (GCC-20 level 2).
      //
      // They are not an exception to the rule above; they are the rule read the other way. A market is named where
      // there is no row to take one from -- a note, a setting, a seller-task decision -- and never where there is.
      'assignSupportIssue':
          "/support-issues/{id}/assignment -- the issue's own market, read off the row (L2-1)",
      'askStockReview':
          "/stock-reviews -- the product's own market, read off the row (L2-2)",
      'acknowledgeAlert':
          "/alerts/{id}/acknowledgement -- the alert's own market, resolved from the live list (L2-3)",
      'ownProduct':
          "/own-products/{id} -- the product's own market, read off the row (F-036)",
      'writeProductWords':
          "/own-products/{id}/words -- the product's own market, read off the row (F-036)",
      'addProductPicture':
          "/own-products/{id}/pictures -- the product's own market, read off the row (F-036)",
      'showOrHideProduct':
          "/own-products/{id}/visibility -- the product's own market, read off the row (F-036)",
      'writeProductDetails':
          "/own-products/{id}/details -- the product's own market, read off the row (F-048)",
      'figures':
          "/own-products/{id}/figures -- the product's own market, read off the row (F-048)",
      'setPrice':
          "/own-products/{id}/price -- the product's own market, read off the row (F-048)",
      'setStock':
          "/own-products/{id}/stock -- the product's own market, read off the row (F-048)",
      'orderStep':
          "/orders/{id}/step -- the order's own market, read off the row (F-036)",
      'moveOrder':
          "/orders/{id}/step -- the order's own market, read off the row (F-036)",
      'orderEnding':
          "/orders/{id}/delivery, /cancellation -- the order's own market, read off the row (SEL-04)",
      'endOrder':
          "/orders/{id}/delivery, /cancellation -- the order's own market, read off the row (SEL-04)",
      'orderRider':
          "/orders/{id}/rider -- the order's own market, read off the row (SEL-04)",
      'appointRider':
          "/orders/{id}/rider -- the order's own market, read off the row (SEL-04)",
      'offlinePayment':
          "/orders/{id}/offline-payment -- the order's own market, read off the row (SEL-04)",
      'confirmOfflinePayment':
          "/orders/{id}/offline-payment -- the order's own market, read off the row (SEL-04)",
      'openOrCloseSupportIssue':
          "/support-issues/{id}/status -- the issue's own market, read off the row (F-036)",
      'conversation':
          "/support-issues/{id}/answers -- the issue's own market, read off the row (SEL-04)",
      'answerCustomer':
          "/support-issues/{id}/answers -- the issue's own market, read off the row (SEL-04)",
      'themes':
          '/themes -- the markets and the theme of each, bounded by the grant as the markets are (F-037)',
      'alertEntities':
          "/alerts/{id} -- the alert's own market too: what is behind it is read for that market alone",
    };

    test(
        'the calls that send no market are these, and every other call sends one',
        () {
      final Map<String, String> sending = <String, String>{
        for (final ({
          String method,
          String path,
          bool declares,
          bool sends
        }) call in calls)
          if (!call.sends)
            call.method: sendNoMarket[call.method] ??
                'ASKS THE SERVER FOR MARKET DATA AND NAMES NO MARKET',
      };

      // Both halves, as the backend's own list is: a call that reads a market and forgets to name one appears here
      // with the shouting line beside it, and a call that stops naming one cannot quietly leave the list either.
      expect(sending, sendNoMarket);
    });

    test(
        'a call that takes a market from its caller sends that market, and no other call sends one',
        () {
      expect(
          calls.map((({
                    String method,
                    String path,
                    bool declares,
                    bool sends
                  }) call) =>
              call.path),
          containsAll(<String>[
            '/offers',
            r'/offers/$offerId/state',
            r'/coupons/$couponId',
            '/product-sets',
            '/theme-publication'
          ]),
          reason: 'the calls of the newest repository are read here too');

      for (final ({String method, String path, bool declares, bool sends}) call
          in calls) {
        expect(call.sends, call.declares,
            reason:
                '${call.method} (${call.path}) declares=${call.declares} sends=${call.sends}');
      }
    });
  });

  group('the daily management and the themes (F-036, F-037, F-048)', () {
    String everyNewScreen() => code.entries
        .where((MapEntry<String, List<(int, String)>> file) => RegExp(
                r'(own_products|product_figures|product_details|offers|coupons|coupon_form|product_sets|set_rule|theme_publication|changes_widget|switch_widgets|banners|coupon_drafts|campaign_drafts|readiness|themes|theme_fields|theme_picture_sheet|form_widgets|order_step_sheet)')
            .hasMatch(file.key))
        .expand((MapEntry<String, List<(int, String)>> file) => file.value)
        .map(((int, String) line) => line.$2)
        .join('\n');

    test('no screen of theirs holds a list of markets of its own', () {
      expect(everyNewScreen(), isNotEmpty);
      expect(
          everyNewScreen(), isNot(matches(RegExp("'(SA|AE|KW|QA|BH|OM|EG)'"))),
          reason: 'which markets there are is the server\'s to say');
    });

    String callsOf(List<String> parts) => parts
        .expand((String part) => code[
            'lib/features/platform_admin/domain/repositories/platform_admin_${part}_repository.dart']!)
        .map(((int, String) line) => line.$2)
        .join('\n');

    test(
        'no call of theirs starts a campaign, delivers, cancels, refunds or gives a permission',
        () {
      expect(
          callsOf(<String>['management', 'theme', 'commerce']),
          isNot(matches(RegExp(
              'campaigns/|deliver|cancel|refund|permission|activate',
              caseSensitive: false))));
    });

    test(
        'a price, a stock and a published theme are sent with what was on the page',
        () {
      final String services = <String>['commerce', 'theme']
          .expand((String part) => code[
              'lib/features/platform_admin/domain/services/platform_admin_${part}_service.dart']!)
          .map(((int, String) line) => line.$2)
          .join('\n');

      expect("'seen'".allMatches(services), hasLength(3));
    });
  });

  group('the acts of daily operations (GCC-20 level 2)', () {
    /// One call of the repository, read from the lines `code` holds rather than from the file.
    ///
    /// The difference is the comments, and it is the whole difference: these rules ask whether a call SENDS a market,
    /// and three of these calls carry a comment that says, in English, why they send none. `// No market: the alert's
    /// market is the alert's own` contains `market:`, so the assertion that the call has no `market:` in it matched
    /// the sentence explaining that it has none. The file's own `code` map already drops comments, for exactly this
    /// reason, and these six reads were the ones that went round it to `readAsStringSync()`.
    String theCall(String method) {
      final String repository = code[
              'lib/features/platform_admin/domain/repositories/platform_admin_repository.dart']!
          .map(((int, String) line) => line.$2)
          .join('\n');
      final int start = repository.indexOf(method);
      expect(start, greaterThan(-1),
          reason: '$method is not in the repository at all');

      return repository.substring(start, repository.indexOf('      );', start));
    }

    test(
        'are reached only by a grant that holds the capability AND is of the class',
        () {
      // A capability is not a level, and the home screen is where the app says so:
      // a tab whose actions belong to a class is offered when `can()` AND
      // `isAtLeast()` are both true, never on the capability alone.
      final String home = File(
              'lib/features/platform_admin/screens/platform_admin_home_screen.dart')
          .readAsStringSync();

      expect(
          home,
          contains(
              '_controller.can(tab.capability) && _controller.isAtLeast(tab.level)'));
      expect(home, contains('PlatformAdminLevel.dailyOperations'));
    });

    test('send no market with an assignment: it is the issue\'s own', () {
      // The server reads the market off the row and checks it against the grant, so
      // the app has nothing to claim and must claim nothing. A `market` in the body
      // of this call would be a second answer to a question the server already has
      // one for, and the one that is wrong is the one nobody tested.
      final String call = theCall('assignSupportIssue');

      expect(call, contains("'assignee_id': assigneeId"));
      expect(call, isNot(contains("'market'")));
      expect(call, isNot(contains('market:')));
    });

    test('send no market with a stock review either: it is the product\'s own',
        () {
      final String call = theCall('askStockReview');

      expect(call, contains("'product_id': productId"));
      expect(call, isNot(contains("'market'")));
      expect(call, isNot(contains('market:')));
    });

    test('a market note DOES send a market, because a note is about one', () {
      // The exception that makes the rule readable: there is no row to take the market from, so the
      // market is named and the server validates it against the grant through MarketSelector (L2-4).
      final String call = theCall('writeMarketNote');

      expect(call, contains("'market': market"));
      expect(call, contains("'note': note"));
    });

    test(
        'send no market with an alert acknowledgement either: it is the alert\'s own',
        () {
      // The server resolves the id in the path against the live list for this grant, which IS the
      // market check. A client that could name a market could name another's (L2-3).
      final String call = theCall('acknowledgeAlert');

      expect(call, contains("/alerts/\$alertId/acknowledgement"));
      expect(call, isNot(contains("'market'")));
      expect(call, isNot(contains('market:')));
    });

    test(
        'a market setting change sends a market AND sends `value` even when it is null',
        () {
      // The market, because a setting is OF a market and there is no row to take one from. And `value`
      // unconditionally, because null is how a setting is CLEARED -- a decision, not an omission, and a
      // body that left the key out would be asking the server to guess which (L2-5).
      final String call = theCall('writeMarketSetting');

      expect(call, contains("'market': market"));
      expect(call, contains("'setting': setting"));
      expect(call, contains("'value': value"));
      expect(call, isNot(contains('if (value')),
          reason: 'null must be SENT, not left out');
    });

    test(
        'a seller-task decision sends a market, a shop, a task and a decision, and the reason only when given',
        () {
      // The market, because a decision is OF a market and there is no row to take one from -- unlike the
      // stock review and the alert acknowledgement, whose market is the row's. The note is left OUT when
      // there is none, which is the opposite call from `value` above and for the opposite reason: an
      // absent reason is not a cleared one, and a setting's null IS the clearing (L2-6).
      final String call = theCall('decideSellerTask');

      expect(call, contains("'market': market"));
      expect(call, contains("'seller_id': sellerId"));
      expect(call, contains("'task': task"));
      expect(call, contains("'decision': decision"));
      expect(
          call, contains("if (note != null && note.isNotEmpty) 'note': note"));
    });

    test('the app never decides for itself which tasks may be decided about',
        () {
      // The three tasks, the two decisions and the out-of-scope list are all read from the server's meta.
      // A list hard-coded here would be a second answer to the question the server already answers, and the
      // one that is wrong is the one nobody tested (L2-6).
      final String screen = File(
              'lib/features/platform_admin/screens/platform_admin_seller_task_approvals_screen.dart')
          .readAsStringSync();

      expect(screen, contains('scope.tasksInScope'));
      expect(screen, contains('scope.notInScope'));
      expect(screen, isNot(contains("'payouts.request'")),
          reason: 'the tasks are the server\'s list, never the app\'s');
      expect(screen, isNot(contains("'promotions.manage'")));
      expect(screen, isNot(contains("'staff.manage'")));
    });

    test(
        'name the capability by the word the server uses, not by the enum\'s own',
        () {
      final String capabilities = File(
              'lib/features/platform_admin/domain/models/platform_admin_capability_models.dart')
          .readAsStringSync();

      expect(capabilities, contains("supportAssignment('support_assignment')"));
      expect(capabilities, contains('capability.wireName == value'));
    });

    test(
        'are refused by a class the app has never heard of, rather than compared as numbers',
        () {
      final String level = File(
              'lib/features/platform_admin/domain/models/platform_admin_level.dart')
          .readAsStringSync();
      final String profile = File(
              'lib/features/platform_admin/domain/models/platform_admin_session_models.dart')
          .readAsStringSync();

      // `parse` answers null for a level this build does not know, and `isAtLeast`
      // reads that null as false: a grant row at a level nobody implemented is
      // offered nothing, which is what the server does with one too.
      expect(level, contains('static PlatformAdminLevel? parse(int value)'));
      expect(profile,
          contains('return held != null && held.value >= needed.value;'));
    });
  });
}
