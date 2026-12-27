import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';

import 'support/harness.dart';
import 'support/management_shell.dart';
import 'support/scripted_adapter.dart';

/// Light work on the draft of a theme from the phone (F-037), through the real layers of the app, against the answers of
/// the backend's own contract files.
void main() {
  Map<Object?, Object?> bodyOf(RecordedRequest request) =>
      request.data! as Map<Object?, Object?>;

  Future<ManagementShell> openThemes(WidgetTester tester,
      {ManagementShell? shell,
      Locale locale = PlatformAdminHarness.english}) async {
    final ManagementShell opened = shell ?? await ManagementShell.signIn();
    await opened.pump(tester, locale: locale);
    await ManagementShell.open(tester, Icons.palette_outlined);
    return opened;
  }

  Future<ManagementShell> openDraft(WidgetTester tester,
      {ManagementShell? shell}) async {
    final ManagementShell opened = await openThemes(tester, shell: shell);
    await ManagementShell.press(
        tester, ManagementShell.button('Open the draft'));
    return opened;
  }

  Future<ManagementShell> openSection(WidgetTester tester,
      {ManagementShell? shell}) async {
    final ManagementShell opened = await openDraft(tester, shell: shell);
    await ManagementShell.press(tester, find.text('Hero banner'));
    return opened;
  }

  ServerAnswer changed(
      String name, void Function(Map<String, dynamic> data) change) {
    final Map<String, dynamic> body = Map<String, dynamic>.from(
        ManagementShell.management(name).body! as Map);
    final Map<String, dynamic> data =
        Map<String, dynamic>.from(body['data'] as Map);
    change(data);
    return (status: 200, body: <String, Object?>{...body, 'data': data});
  }

  const String stamp = 'the-stamp-it-has-now';
  String stampOfTheDraft() =>
      ((ManagementShell.management('theme_draft').body! as Map)['data']
          as Map)['stamp'] as String;

  testWidgets(
      'the markets are the ones the server lists, each with the theme it is served',
      (WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn();
    final Map<Object?, Object?> kuwait =
        (((ManagementShell.management('themes').body! as Map)['data'] as List)
            .single) as Map<Object?, Object?>;
    shell.answer('GET /themes', <ServerAnswer>[
      (
        status: 200,
        body: <String, Object?>{
          'data': <Object?>[
            kuwait,
            <String, Object?>{
              'market': 'EG',
              'can_be_edited': false,
              'theme': null,
              'published': null,
              'draft': null
            },
          ],
        }
      )
    ]);
    await openThemes(tester, shell: shell);

    expect(find.text('Kuwait'), findsOneWidget);
    expect(find.text('Kuwait look'), findsOneWidget);
    expect(find.text('EG'), findsOneWidget,
        reason:
            'a market this version of the app has not heard of is still there');
    expect(ManagementShell.button('Open the draft'), findsOneWidget);
    expect(
        find.text('This market has no design of its own yet.'), findsOneWidget);
    expect(ManagementShell.button('Start a design'), findsOneWidget);
  });

  group('a market without a design of its own', () {
    Future<ManagementShell> openQatar(WidgetTester tester,
        {Set<PlatformCapability> without = const <PlatformCapability>{},
        Locale locale = PlatformAdminHarness.english}) async {
      final ManagementShell shell =
          await ManagementShell.signIn(without: without);
      final Object? kuwait =
          ((ManagementShell.management('themes').body! as Map)['data'] as List)
              .single;
      Map<String, Object?> qatar({required bool hasItsOwn}) =>
          <String, Object?>{
            ...kuwait! as Map<String, dynamic>,
            'market': 'QA',
            'can_be_edited': hasItsOwn,
            'theme': <String, Object?>{
              'name': 'Shop look',
              'is_own': hasItsOwn
            },
          };
      shell.answer('GET /themes', <ServerAnswer>[
        for (final bool hasItsOwn in <bool>[false, true])
          (
            status: 200,
            body: <String, Object?>{
              'data': <Object?>[qatar(hasItsOwn: hasItsOwn)]
            }
          )
      ]);
      shell.answer('GET /theme-starts', <ServerAnswer>[
        changed('theme_starts', (Map<String, dynamic> data) {
          data['has_its_own'] = false;
          data['themes'] = <Object?>[
            <String, Object?>{
              'market': 'KW',
              'name': 'Kuwait look',
              'version': 'Restored from #1',
              'sections': 2
            }
          ];
        })
      ]);
      shell.answer('POST /theme-starts', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{
              'draft_id': 9,
              'stamp': stamp,
              'steps': <String, Object?>{'undo': 0, 'redo': 0},
              'left_out': <String>['Make-up'],
              'not_brought': <String, Object?>{
                'products': 2,
                'pictures': 0,
                'banners': 0
              },
            }
          }
        )
      ]);
      await openThemes(tester, shell: shell, locale: locale);
      return shell;
    }

    testWidgets(
        'is given a draft of a ready-made one, whose picture and pages are seen first',
        (WidgetTester tester) async {
      final ManagementShell shell = await openQatar(tester);
      await ManagementShell.press(
          tester, ManagementShell.button('Start a design'));

      expect(shell.sent('GET /theme-starts').single.uri.queryParameters,
          <String, String>{'market': 'QA'});
      expect(find.text('LAVKOO Beauty House'), findsOneWidget);
      expect(find.text('Pages: 18 · Sections: 120'), findsOneWidget);
      expect(
          find.byWidgetPredicate((Widget widget) =>
              widget is PlatformPicture &&
              (widget.address ?? '').endsWith('beauty_house.webp')),
          findsOneWidget);
      expect(
          find.textContaining('until the design is published'), findsOneWidget);

      await ManagementShell.press(
          tester, ManagementShell.button('Start with this design').at(1));
      expect(shell.writes, isEmpty, reason: 'nothing is made before a yes');
      await ManagementShell.agree(tester);

      final RecordedRequest sent = shell.sent('POST /theme-starts').single;
      expect(sent.uri.queryParameters, <String, String>{'market': 'QA'});
      expect(bodyOf(sent), <String, Object?>{'starter': 'beauty_house'});
      expect(find.text('Hero banner'), findsOneWidget,
          reason: 'the draft that was made is opened');
      expect(find.textContaining('Products: 2'), findsOneWidget);
      expect(find.textContaining('Make-up'), findsOneWidget);
    });

    testWidgets('is given a copy of the one of another market',
        (WidgetTester tester) async {
      final ManagementShell shell = await openQatar(tester);
      await ManagementShell.press(
          tester, ManagementShell.button('Start a design'));
      await ManagementShell.press(
          tester, ManagementShell.button('Start with this design').first);
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /theme-starts').single),
          <String, Object?>{'from_market': 'KW'});
    });

    testWidgets('sees what customers see of another market, in Arabic too',
        (WidgetTester tester) async {
      await openQatar(tester, locale: PlatformAdminHarness.arabic);
      await ManagementShell.press(
          tester, ManagementShell.button('بدء تصميم'));

      expect(find.textContaining('مستعادة من النسخة #1'), findsOneWidget);
      expect(find.textContaining('Restored from'), findsNothing);
    });

    testWidgets('is only told of to a grant that cannot start one',
        (WidgetTester tester) async {
      await openQatar(tester,
          without: <PlatformCapability>{PlatformCapability.themeStarts});

      expect(ManagementShell.button('Start a design'), findsNothing);
      expect(find.textContaining('Give it one at the panel'), findsOneWidget);
    });
  });

  group('a ready-made section', () {
    testWidgets(
        'is chosen by its picture, added to the draft with its stamp, and its form is opened',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /theme-parts', <ServerAnswer>[
        changed('theme_change',
            (Map<String, dynamic> data) => data['section_id'] = 4)
      ]);
      await openDraft(tester, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Add a section'));

      expect(shell.sent('GET /theme-parts').single.uri.queryParameters,
          <String, String>{'market': 'KW', 'page': 'home'});
      expect(find.text('Editorial banner'), findsOneWidget);
      expect(find.text('Beauty collections'), findsOneWidget);

      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.ancestor(
                  of: find.text('Editorial banner'),
                  matching: find.byType(PlatformAdminPanel)),
              matching: find.text('Add to the draft')));
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /theme-parts').single), <String, Object?>{
        'stamp': stampOfTheDraft(),
        'page': 'home',
        'part': 'story'
      });
      expect(shell.sent('GET /theme-sections/4'), isNotEmpty);
      expect(ManagementShell.button('Save to the draft'), findsOneWidget);
    });

    testWidgets(
        'that was refused leaves the list where it was, with the reason',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /theme-parts', <ServerAnswer>[
        (
          status: 409,
          body: <String, Object?>{
            'errors': <Object?>[
              <String, Object?>{
                'code': 'not_possible',
                'reason': 'section_does_not_fit_the_page'
              }
            ]
          }
        )
      ]);
      await openDraft(tester, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Add a section'));
      await ManagementShell.press(
          tester, ManagementShell.button('Add to the draft').first);
      await ManagementShell.agree(tester);

      expect(
          find.text('This section cannot stand on this page.'), findsOneWidget);
      expect(find.text('Editorial banner'), findsOneWidget);
    });

    testWidgets('is not offered to a grant that cannot add one',
        (WidgetTester tester) async {
      await openDraft(tester,
          shell: await ManagementShell.signIn(without: <PlatformCapability>{
            PlatformCapability.themeAdditions
          }));

      expect(ManagementShell.button('Add a section'), findsNothing);
    });
  });

  testWidgets('a picture of the draft says what fits it, on its field',
      (WidgetTester tester) async {
    await openSection(tester);
    await ManagementShell.press(tester, find.byIcon(Icons.edit_outlined));

    expect(find.textContaining('Best size:'), findsWidgets);
  });

  group('putting the draft in front of customers', () {
    Future<ManagementShell> openPublication(WidgetTester tester,
        {ManagementShell? shell}) async {
      final ManagementShell opened = await openDraft(tester, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Publish or keep'));
      return opened;
    }

    Finder inDialog(String words) =>
        find.descendant(of: find.byType(Dialog), matching: find.text(words));

    testWidgets(
        'says what customers see and what they will see, and is sent with both',
        (WidgetTester tester) async {
      final ManagementShell shell = await openPublication(tester);
      expect(find.text('Kuwait look v1'), findsNWidgets(2));
      expect(shell.writes, isEmpty);

      await ManagementShell.press(
          tester, ManagementShell.button('Publish the theme'));
      expect(inDialog('Kuwait look v1'), findsNWidgets(2));
      expect(inDialog('Draft of #1'), findsNWidgets(2));
      expect(shell.writes, isEmpty, reason: 'nothing is sent before a yes');
      await ManagementShell.agree(tester);

      final RecordedRequest sent = shell.sent('POST /theme-publication').single;
      expect(sent.uri.queryParameters['market'], 'KW');
      expect(bodyOf(sent), <String, Object?>{
        'draft_id': 2,
        'stamp': stamp,
        'seen': <String, Object?>{'web': 1, 'app': 1},
      });
      expect(find.text('The theme is published'), findsOneWidget);
    });

    testWidgets(
        'is refused when customers see another version by now, and says nothing was published',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /theme-publication', <ServerAnswer>[
        ManagementShell.management('error_theme_version_changed')
      ]);
      await openPublication(tester, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Publish the theme'));
      await ManagementShell.agree(tester);

      expect(
          find.text(
              'Customers now see another version than the one shown here'),
          findsOneWidget);
      expect(find.text('The theme is published'), findsNothing);
      await ManagementShell.press(
          tester, ManagementShell.button('Read it again'));
      expect(shell.sent('GET /theme-publication'), hasLength(2));
    });

    testWidgets('sends nothing when the question is turned down',
        (WidgetTester tester) async {
      final ManagementShell shell = await openPublication(tester);
      await ManagementShell.press(
          tester, ManagementShell.button('Publish the theme'));
      await ManagementShell.press(tester, inDialog('Cancel'));

      expect(find.byType(Dialog), findsNothing);
      expect(shell.writes, isEmpty);
    });

    testWidgets('names every market that sees the theme',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /theme-publication', <ServerAnswer>[
        changed(
            'theme_publication',
            (Map<String, dynamic> data) =>
                data['markets'] = <Object?>['SA', 'AE'])
      ]);
      await openPublication(tester, shell: shell);
      expect(find.text('Saudi Arabia · UAE'), findsOneWidget);

      await ManagementShell.press(
          tester, ManagementShell.button('Publish the theme'));
      expect(
          find.descendant(
              of: find.byType(Dialog),
              matching: find.textContaining('Saudi Arabia · UAE')),
          findsOneWidget);
    });

    testWidgets('is left to an operator of every market that sees it',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /theme-publication', <ServerAnswer>[
        changed('theme_publication',
            (Map<String, dynamic> data) => data['may_publish'] = false)
      ]);
      await openPublication(tester, shell: shell);

      expect(find.textContaining('markets outside your grant'), findsOneWidget);
      await ManagementShell.press(
          tester, ManagementShell.button('Publish the theme'));
      expect(find.byType(Dialog), findsNothing);
      expect(shell.writes, isEmpty);
    });

    testWidgets('waits for what the server found to be put right',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /theme-publication', <ServerAnswer>[
        changed(
            'theme_publication',
            (Map<String, dynamic> data) => data['blocking'] = <Object?>[
                  <String, Object?>{
                    'section_id': 3,
                    'page': 'home',
                    'section': 'Hero banner',
                    'reason': 'The picture is missing',
                    'remedy': 'Choose a picture'
                  }
                ])
      ]);
      await openPublication(tester, shell: shell);

      expect(find.text('Hero banner: The picture is missing'), findsOneWidget);
      expect(
          tester
              .widget<ButtonStyleButton>(
                  ManagementShell.button('Publish the theme'))
              .onPressed,
          isNull);
    });

    testWidgets('and keeping it are each for the grant that holds them',
        (WidgetTester tester) async {
      final ManagementShell shell = await openPublication(tester,
          shell: await ManagementShell.signIn(without: <PlatformCapability>{
            PlatformCapability.themePublication
          }));
      expect(ManagementShell.button('Publish the theme'), findsNothing);

      await ManagementShell.type(
          tester, 'Name of the version', 'Before the feast');
      await ManagementShell.settle(tester);
      await ManagementShell.press(
          tester, ManagementShell.button('Keep this version'));
      await ManagementShell.agree(tester);
      expect(
          bodyOf(shell.sent('POST /theme-versions').single), <String, Object?>{
        'draft_id': 2,
        'stamp': stamp,
        'name': 'Before the feast'
      });
    });

    testWidgets('is not offered to a grant that holds neither',
        (WidgetTester tester) async {
      await openDraft(tester,
          shell: await ManagementShell.signIn(without: <PlatformCapability>{
            PlatformCapability.themePublication,
            PlatformCapability.themeVersions
          }));

      expect(ManagementShell.button('Publish or keep'), findsNothing);
    });
  });

  testWidgets('an earlier version comes back as the draft, after a question',
      (WidgetTester tester) async {
    final ManagementShell shell = await openDraft(tester);
    await ManagementShell.press(tester, find.byIcon(Icons.history_rounded));
    expect(ManagementShell.button('Restore'), findsOneWidget,
        reason: 'the draft itself is not restored');
    await ManagementShell.press(tester, ManagementShell.button('Restore'));
    expect(shell.writes, isEmpty);
    await ManagementShell.agree(tester);

    expect(bodyOf(shell.sent('POST /theme-versions/1/restoration').single),
        <String, Object?>{'draft_id': 2});
    expect(find.text('The version is your draft now'), findsOneWidget);
  });

  testWidgets('an earlier version is not restored by a grant that cannot',
      (WidgetTester tester) async {
    await openDraft(tester,
        shell: await ManagementShell.signIn(without: <PlatformCapability>{
          PlatformCapability.themeRestoration
        }));
    await ManagementShell.press(tester, find.byIcon(Icons.history_rounded));

    expect(find.text('Kuwait look v1'), findsWidgets);
    expect(ManagementShell.button('Restore'), findsNothing);
  });

  testWidgets('a market with no draft is offered one, after a question',
      (WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn();
    shell.answer('GET /theme-draft', <ServerAnswer>[
      ManagementShell.management('error_theme_draft_not_found'),
      ManagementShell.management('theme_draft'),
    ]);
    await openDraft(tester, shell: shell);
    expect(
        find.text(
            'There is no draft. Start one from the design customers see now.'),
        findsOneWidget);

    await ManagementShell.press(
        tester, ManagementShell.button('Start a draft'));
    expect(shell.writes, isEmpty);
    await ManagementShell.agree(tester);

    expect(shell.sent('POST /theme-draft').single.uri.queryParameters['market'],
        'KW');
    expect(find.text('Hero banner'), findsOneWidget);
  });

  group('the sections of a page', () {
    testWidgets(
        'are moved with the buttons, and sent in one piece with the stamp of the draft',
        (WidgetTester tester) async {
      final ManagementShell shell = await openDraft(tester);
      await ManagementShell.press(tester, find.byTooltip('Move down'));
      expect(shell.writes, isEmpty, reason: 'moving one is not yet writing');

      await ManagementShell.press(
          tester, ManagementShell.button('Save the order'));
      await ManagementShell.agree(tester);

      expect(
          bodyOf(shell.sent('POST /theme-draft/order').single),
          <String, Object?>{
            'stamp': stamp,
            'page': 'home',
            'sections': <int>[4, 3],
          });
      expect(shell.sent('GET /theme-draft'), hasLength(2),
          reason: 'the draft is read again for its new stamp');
      expect(ManagementShell.button('Save the order'), findsNothing);
    });

    testWidgets('are moved by dragging as well', (WidgetTester tester) async {
      final ManagementShell shell = await openDraft(tester);
      final Offset from =
          tester.getCenter(find.byIcon(Icons.drag_indicator_rounded).first);
      final TestGesture finger = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 50));
      for (int step = 0; step < 10; step++) {
        await finger.moveBy(const Offset(0, 24));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await finger.up();
      await ManagementShell.settle(tester);
      await ManagementShell.press(
          tester, ManagementShell.button('Save the order'));
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /theme-draft/order').single)['sections'],
          <int>[4, 3]);
    });

    testWidgets('are hidden in the draft only', (WidgetTester tester) async {
      final ManagementShell shell = await openDraft(tester);
      await ManagementShell.press(
          tester, find.byTooltip('Hide the section').last);
      expect(
          find.textContaining('Customers do not see it yet.'), findsOneWidget);
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /theme-sections/4/visibility').single),
          <String, Object?>{'stamp': stamp, 'state': 'hidden'});
    });
  });

  testWidgets(
      'the last step is undone, and nothing is offered to be done again',
      (WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn();
    shell.answer('GET /theme-draft', <ServerAnswer>[
      changed(
          'theme_draft',
          (Map<String, dynamic> data) =>
              data['steps'] = <String, int>{'undo': 2, 'redo': 0})
    ]);
    await openDraft(tester, shell: shell);
    expect(
        tester
            .widget<ButtonStyleButton>(ManagementShell.button('Do again'))
            .onPressed,
        isNull);

    await ManagementShell.press(tester, ManagementShell.button('Undo'));
    await ManagementShell.agree(tester);
    expect(bodyOf(shell.sent('POST /theme-draft/step').single),
        <String, Object?>{'stamp': stamp, 'direction': 'undo'});
  });

  group('the form of a section', () {
    testWidgets(
        'is drawn from what the server says of it, and sends only what changed',
        (WidgetTester tester) async {
      final ManagementShell shell = await openSection(tester);
      for (final String label in <String>[
        'Display style',
        'Autoplay',
        'Interval ms',
        'Slow zoom animation'
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(
          find.text('Settings of this section that are only at the panel: 1'),
          findsOneWidget);
      expect(
          tester
              .widget<ButtonStyleButton>(
                  ManagementShell.button('Save to the draft'))
              .onPressed,
          isNull);

      await ManagementShell.press(tester, find.text('Display style'));
      await ManagementShell.press(tester, find.text('Split').last);
      await ManagementShell.press(tester, find.byType(Switch));
      await ManagementShell.press(
          tester, ManagementShell.button('Save to the draft'));
      await ManagementShell.agree(tester);

      expect(
          bodyOf(shell.sent('POST /theme-sections/4/words').single),
          <String, Object?>{
            'stamp': stamp,
            'fields': <String, Object?>{
              'hero_style': 'split',
              'autoplay': false
            },
          });
    });

    testWidgets('a card has a form of its own, with a picture of the shop',
        (WidgetTester tester) async {
      final ManagementShell shell = await openSection(tester);
      await ManagementShell.press(tester, find.byTooltip('Edit the card'));

      final PlatformPictureField image = tester
          .widgetList<PlatformPictureField>(find.byType(PlatformPictureField))
          .firstWhere((PlatformPictureField field) => field.name == 'Image');
      expect(image.address, isNull);
      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byWidget(image), matching: find.byType(TextButton)));
      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byType(BottomSheet),
              matching: find.bySemanticsLabel('Spring')));

      await ManagementShell.type(tester, 'Subtitle', 'For the evening');
      await ManagementShell.press(
          tester, ManagementShell.button('Save to the draft'));
      await ManagementShell.agree(tester);

      final Map<Object?, Object?> body =
          bodyOf(shell.sent('POST /theme-sections/4/words').single);
      expect(body['card'], 2);
      expect(body['fields'], <String, Object?>{
        'image': '/storage/theme-assets/1/theme-1-picture-600x600.jpg',
        'subtitle': 'For the evening',
      });
    });

    testWidgets(
        'a picture of the phone is kept for the market first, and then used',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(chosen: ManagementShell.picture);
      shell.answer('POST /theme-pictures', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{
              'id': 9,
              'url': '/storage/theme-assets/1/new.jpg',
              'label': ''
            }
          }
        )
      ]);
      await openSection(tester, shell: shell);
      await ManagementShell.press(tester, find.byTooltip('Edit the card'));
      await ManagementShell.press(
          tester, ManagementShell.button('Choose a picture'));
      await ManagementShell.press(
          tester, ManagementShell.button('Add from this phone'));
      await ManagementShell.agree(tester);

      expect(
          (shell.sent('POST /theme-pictures').single.data! as FormData)
              .files
              .single
              .key,
          'picture');
      expect(find.byType(BottomSheet), findsNothing);
      expect(
          tester
              .widgetList<PlatformPictureField>(
                  find.byType(PlatformPictureField))
              .where((PlatformPictureField field) =>
                  field.address == '/storage/theme-assets/1/new.jpg'),
          hasLength(1));
    });

    testWidgets(
        'a draft somebody else changed is not written over: it is read again',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /theme-sections/4/words', <ServerAnswer>[
        ManagementShell.management('error_theme_draft_changed')
      ]);
      await openSection(tester, shell: shell);
      await ManagementShell.press(tester, find.byType(Switch));
      await ManagementShell.press(
          tester, ManagementShell.button('Save to the draft'));
      await ManagementShell.agree(tester);

      expect(find.text('Somebody else changed the draft.'), findsOneWidget);
      expect(shell.sent('POST /theme-sections/4/words'), hasLength(1),
          reason: 'it is never forced');

      await ManagementShell.press(
          tester, ManagementShell.button('Read the draft again'));
      expect(shell.sent('GET /theme-sections/4'), hasLength(2));
      expect(find.text('Somebody else changed the draft.'), findsNothing);
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue,
          reason: 'the form is the draft\'s again');
    });

    testWidgets('every language of a field is written under its own key',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /theme-sections/4', <ServerAnswer>[
        changed(
            'theme_section',
            (Map<String, dynamic> data) => data['fields'] = <Object?>[
                  <String, Object?>{
                    'key': 'title',
                    'type': 'text',
                    'label': 'Title',
                    'value': 'Glow',
                    'languages': <Object?>[
                      <String, Object?>{
                        'key': 'title_sa',
                        'locale': 'sa',
                        'value': null
                      },
                    ],
                  },
                  <String, Object?>{
                    'key': 'soon',
                    'type': 'a_type_of_tomorrow',
                    'label': 'Soon',
                    'value': 1
                  },
                ])
      ]);
      await openSection(tester, shell: shell);
      expect(find.text('Soon'), findsNothing,
          reason: 'a type this app cannot draw is left to the panel');

      final PlatformTextField arabic = tester.widget<PlatformTextField>(
          ManagementShell.fieldNamed('Title · Arabic'));
      expect(arabic.direction, TextDirection.rtl);
      await ManagementShell.type(tester, 'Title · Arabic', 'إشراقة');
      await ManagementShell.press(
          tester, ManagementShell.button('Save to the draft'));
      await ManagementShell.agree(tester);

      expect(
          bodyOf(shell.sent('POST /theme-sections/4/words').single)['fields'],
          <String, Object?>{'title_sa': 'إشراقة'});
    });
  });

  group('the look', () {
    testWidgets(
        'a colour is taken from the brand\'s own, and sent under its part',
        (WidgetTester tester) async {
      final ManagementShell shell = await openDraft(tester);
      await ManagementShell.press(
          tester, ManagementShell.button('Colours and motion'));
      await ManagementShell.press(tester, find.text('#C9A77E'));
      expect(find.text('Colours of the brand'), findsOneWidget);
      await ManagementShell.press(tester, find.byTooltip('#053522'));
      await ManagementShell.press(
          tester, ManagementShell.button('Use this colour'));
      await ManagementShell.press(
          tester, ManagementShell.button('Save to the draft'));
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /theme-look').single), <String, Object?>{
        'stamp': stamp,
        'look': <String, Object?>{
          'light': <String, Object?>{'accent': '#053522'},
        },
      });
    });

    testWidgets('colours that cannot be read are refused with the reason',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /theme-look', <ServerAnswer>[
        (
          status: 409,
          body: <String, Object?>{
            'errors': <Object?>[
              <String, Object?>{
                'code': 'not_possible',
                'reason': 'colours_cannot_be_read_on_each_other'
              }
            ]
          }
        )
      ]);
      await openDraft(tester, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Colours and motion'));
      await ManagementShell.press(tester, find.text('Glass'));
      await ManagementShell.press(tester, find.byType(Switch));
      await ManagementShell.press(
          tester, ManagementShell.button('Save to the draft'));
      await ManagementShell.agree(tester);

      expect(
          find.text(
              'Words could not be read in these colours. Choose colours further apart.'),
          findsOneWidget);
    });
  });

  testWidgets(
      'the draft and an earlier version are looked at in the browser, by a link that is asked for each time',
      (WidgetTester tester) async {
    final ManagementShell shell = await openDraft(tester);
    await ManagementShell.press(tester, ManagementShell.button('Preview'));
    await ManagementShell.press(tester, ManagementShell.button('Versions'));
    expect(find.text('Published'), findsOneWidget);
    await ManagementShell.press(
        tester, ManagementShell.button('Preview this version').last);

    expect(shell.openedInBrowser, hasLength(2));
    expect(
        shell.sent('GET /theme-preview').map((RecordedRequest request) =>
            request.uri.queryParameters['version']),
        <String?>[null, '1']);
  });

  testWidgets(
      'offers no act the grant does not hold, and still shows the draft',
      (WidgetTester tester) async {
    final ManagementShell shell =
        await ManagementShell.signIn(without: <PlatformCapability>{
      PlatformCapability.themeDrafts,
      PlatformCapability.themeWords,
      PlatformCapability.themeArrangement,
      PlatformCapability.themeLook,
    });
    await openSection(tester, shell: shell);
    expect(ManagementShell.button('Save to the draft'), findsNothing);
    expect(tester.widget<Switch>(find.byType(Switch).first).onChanged, isNull);
    expect(
        tester
            .widget<IconButton>(
                find.widgetWithIcon(IconButton, Icons.visibility_off_outlined))
            .onPressed,
        isNull);

    await ManagementShell.press(tester, find.byTooltip('Back').last);
    expect(find.text('Hero banner'), findsOneWidget);
    for (final String act in <String>['Undo', 'Do again', 'Save the order']) {
      expect(ManagementShell.button(act), findsNothing, reason: act);
    }
    expect(find.byTooltip('Move down'), findsNothing);
    expect(find.byTooltip('Hide the section'), findsNothing);
    expect(find.byIcon(Icons.drag_indicator_rounded), findsNothing);
  });
}
