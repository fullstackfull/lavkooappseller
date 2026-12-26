import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';

import 'support/contract.dart';
import 'support/harness.dart';
import 'support/management_shell.dart';

/// The new parts in both languages, both looks, on the narrowest phone and in letters twice their size, and who is
/// offered them at all.
void main() {
  const Map<PlatformCapability, IconData> parts =
      <PlatformCapability, IconData>{
    PlatformCapability.marketReadiness: Icons.checklist_rounded,
    PlatformCapability.ownProducts: Icons.shopping_bag_outlined,
    PlatformCapability.banners: Icons.view_carousel_outlined,
    PlatformCapability.offers: Icons.bolt_outlined,
    PlatformCapability.coupons: Icons.confirmation_number_outlined,
    PlatformCapability.couponDrafts: Icons.local_offer_outlined,
    PlatformCapability.campaignDrafts: Icons.campaign_outlined,
    PlatformCapability.productSets: Icons.collections_bookmark_outlined,
    PlatformCapability.themes: Icons.palette_outlined,
  };

  /// What stands behind the list of each part: a form of its own, opened by its first button of the kind.
  const Map<PlatformCapability, IconData> forms =
      <PlatformCapability, IconData>{
    PlatformCapability.ownProducts: Icons.add_rounded,
    PlatformCapability.banners: Icons.add_rounded,
    PlatformCapability.offers: Icons.add_rounded,
    PlatformCapability.coupons: Icons.edit_outlined,
    PlatformCapability.couponDrafts: Icons.add_rounded,
    PlatformCapability.campaignDrafts: Icons.add_rounded,
    PlatformCapability.productSets: Icons.add_rounded,
  };

  String word(String key, Locale locale) =>
      (jsonDecode(File('assets/language/${locale.languageCode}.json')
          .readAsStringSync()) as Map)[key] as String;

  void nothingIsWrong(WidgetTester tester, String where) {
    expect(tester.takeException(), isNull, reason: where);
    expect(
        PlatformAdminHarness.texts(tester)
            .where((String text) => text.contains('platform_admin_')),
        isEmpty,
        reason: where);
  }

  for (final Locale locale in <Locale>[
    PlatformAdminHarness.english,
    PlatformAdminHarness.arabic
  ]) {
    for (final bool darkTheme in <bool>[false, true]) {
      for (final MapEntry<PlatformCapability, IconData> part in parts.entries) {
        testWidgets(
            '${part.key.wireName} fits the narrowest phone in letters twice their size, '
            '${locale.languageCode}, ${darkTheme ? 'dark' : 'light'}',
            (WidgetTester tester) async {
          final ManagementShell shell = await ManagementShell.signIn();
          await shell.pump(tester,
              locale: locale,
              textScale: 2,
              darkTheme: darkTheme,
              size: PlatformAdminHarness.narrowPhone);
          await ManagementShell.open(tester, part.value);
          nothingIsWrong(tester, 'the list');

          final IconData? form = forms[part.key];
          if (form != null) {
            await ManagementShell.reach(tester, find.byIcon(form));
            await ManagementShell.press(tester, find.byIcon(form));
            await ManagementShell.reach(tester, find.byType(PlatformTextField));
            expect(find.byType(PlatformTextField), findsWidgets);
            nothingIsWrong(tester, 'the form');
          }
        });
      }

      testWidgets(
          'the price, the stock and the filing of a product fit too, and the question about a change, '
          '${locale.languageCode}, ${darkTheme ? 'dark' : 'light'}',
          (WidgetTester tester) async {
        final ManagementShell shell = await ManagementShell.signIn();
        await shell.pump(tester,
            locale: locale,
            textScale: 2,
            darkTheme: darkTheme,
            size: PlatformAdminHarness.narrowPhone);
        await ManagementShell.open(tester, Icons.shopping_bag_outlined);
        await ManagementShell.reach(tester, find.text('Rose serum'));
        await ManagementShell.press(tester, find.text('Rose serum'));
        await ManagementShell.reach(tester, find.byIcon(Icons.sell_outlined));
        await ManagementShell.press(tester, find.byIcon(Icons.sell_outlined));
        nothingIsWrong(tester, 'the figures');

        await ManagementShell.reach(tester, find.byType(PlatformTextField));
        await tester.enterText(
            find.descendant(
                of: find.byType(PlatformTextField).first,
                matching: find.byType(TextField)),
            '4.25');
        await ManagementShell.settle(tester);
        final Finder change = ManagementShell.button(
            word('platform_admin_change_price', locale));
        await ManagementShell.reach(tester, change);
        await ManagementShell.press(tester, change);
        expect(find.byType(PlatformChangesWidget), findsOneWidget);
        nothingIsWrong(tester, 'the question');
        await ManagementShell.press(
            tester,
            find.descendant(
                of: find.byType(Dialog),
                matching: find.text(word('cancel', locale))));
        await ManagementShell.press(
            tester, find.byIcon(Icons.arrow_back_rounded).last);

        await ManagementShell.reach(
            tester, find.byIcon(Icons.folder_open_outlined));
        await ManagementShell.press(
            tester, find.byIcon(Icons.folder_open_outlined));
        nothingIsWrong(tester, 'the filing');
      });

      testWidgets(
          'the draft of a theme, a section, its look and its versions fit too, '
          '${locale.languageCode}, ${darkTheme ? 'dark' : 'light'}',
          (WidgetTester tester) async {
        final ManagementShell shell = await ManagementShell.signIn();
        await shell.pump(tester,
            locale: locale,
            textScale: 2,
            darkTheme: darkTheme,
            size: PlatformAdminHarness.narrowPhone);
        await ManagementShell.open(tester, Icons.palette_outlined);
        final Finder open =
            find.text(word('platform_admin_open_theme', locale));
        await ManagementShell.reach(tester, open);
        await ManagementShell.press(tester, open);
        nothingIsWrong(tester, 'the draft');
        for (final IconData icon in <IconData>[
          Icons.palette_outlined,
          Icons.history_rounded,
          Icons.publish_rounded
        ]) {
          await ManagementShell.reach(tester, find.byIcon(icon));
          await ManagementShell.press(tester, find.byIcon(icon));
          nothingIsWrong(tester, '$icon');
          await ManagementShell.press(
              tester, find.byIcon(Icons.arrow_back_rounded).last);
        }
      });
    }
  }

  for (final MapEntry<PlatformCapability, IconData> part in parts.entries) {
    testWidgets(
        '${part.key.wireName} is not offered to a grant that does not name it',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(without: <PlatformCapability>{part.key});
      await shell.pump(tester);
      await tester.tap(find.byIcon(Icons.apps_rounded));
      await ManagementShell.settle(tester);

      final Finder sheet = find.byType(BottomSheet);
      expect(find.descendant(of: sheet, matching: find.byIcon(part.value)),
          findsNothing);
      expect(
          parts.values.where((IconData icon) => find
              .descendant(of: sheet, matching: find.byIcon(icon))
              .evaluate()
              .isNotEmpty),
          hasLength(parts.length - 1));
    });
  }

  testWidgets(
      'a session that ends inside a part ends the shell, and nothing of the part is kept',
      (WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn();
    shell.answer('GET /own-products/700',
        <ServerAnswer>[ManagementShell.contractFile('error_unauthenticated')]);
    await shell.pump(tester);
    await ManagementShell.open(tester, Icons.shopping_bag_outlined);
    await ManagementShell.press(tester, find.text('Rose serum'));

    expect(contractStatus('error_unauthenticated'), 401);
    expect(shell.controller.stage, isNot(PlatformAdminStage.signedIn));
    expect(find.text('Rose serum'), findsNothing);
  });
}
