import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';

import '../support/a_page_with_words.dart';

void main() {
  const List<String> codes = <String>[
    'legal_not_ready', 'stock_zero', 'stock_oversold', 'orders_pending_too_long', 'payments_stuck', 'payments_unreconciled',
    'channels_failing', 'carriers_failing', 'shop_issues_open', 'approvals_pending', 'webhooks_failing', 'books_need_a_person',
  ];
  const List<String> figures = <String>[
    'payments.reconciliation_breaks', 'payments.stuck_attempts', 'integrations.channels.failing_resources',
    'integrations.channels.late_resources', 'integrations.carriers.failing_capabilities', 'integrations.carriers.late_capabilities',
    'issues.open_shop_issues', 'issues.pending_approvals', 'integrations.books.queued_postings',
    'integrations.books.postings_needing_a_person', 'integrations.books.overdue_postings', 'integrations.webhooks.failed_events',
    'integrations.webhooks.failed_carrier_events', 'integrations.webhooks.failed_payment_events',
    'integrations.webhooks.failed_shop_deliveries', 'unattributed',
  ];

  Future<BuildContext> page(WidgetTester tester) async {
    late BuildContext context;
    await openWithWords(tester, Builder(builder: (BuildContext at) {
      context = at;
      return const SizedBox.shrink();
    }), locale: const Locale('ar', 'SA'));

    return context;
  }

  testWidgets('an alert is told in the language of the reader, with its number', (WidgetTester tester) async {
    final BuildContext context = await page(tester);
    for (final String code in codes) {
      final String told = PlatformAdminTexts.alertMessage(context, code, 45, 'the English of the server');
      expect(told, isNot(matches('[A-Za-z]')), reason: code);
      if (code != 'legal_not_ready') expect(told, contains('45'), reason: code);
    }
    expect(PlatformAdminTexts.alertMessage(context, 'a_new_signal', 3, 'as the server says'), 'as the server says');
    expect(PlatformAdminTexts.alertMessage(context, 'stock_zero', null, 'as the server says'), 'as the server says');
  });

  testWidgets('a figure is explained in the language of the reader', (WidgetTester tester) async {
    final BuildContext context = await page(tester);
    final Map<String, String> server = <String, String>{for (final String path in figures) path: 'English', 'a.new.figure': 'as the server says'};
    for (final String path in figures) {
      expect(PlatformAdminTexts.meaning(context, path, server), isNot(matches('[A-Za-z]')), reason: path);
    }
    expect(PlatformAdminTexts.meaning(context, 'a.new.figure', server), 'as the server says');
    expect(PlatformAdminTexts.meaning(context, 'unattributed', const <String, String>{}), isNull);
  });
}
