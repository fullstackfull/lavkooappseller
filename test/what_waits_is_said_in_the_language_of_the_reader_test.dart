import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/action_center/helper/insight_words.dart';

import 'support/a_page_with_words.dart';

const Locale _arabic = Locale('ar', 'SA');
const Locale _english = Locale('en', 'US');

Future<(String, String?)> _read(
    WidgetTester tester, Locale language, InsightWords words) async {
  late (String, String?) read;
  await openWithWords(
    tester,
    Builder(builder: (BuildContext context) {
      read = (words.about(context), words.state(context));
      return const SizedBox.shrink();
    }),
    locale: language,
  );
  return read;
}

void main() {
  const InsightWords late = InsightWords(
      type: 'ORDER_SLA',
      body: 'Order #102923 is 3d 11h past its ship-by time.',
      facts: <String, dynamic>{'order_id': 102923, 'hours_left': -83.05});
  for (final (Locale language, (String, String) said)
      in <(Locale, (String, String))>[
    (_arabic, ('طلب \u2066#102923\u2069', 'متأخر 3 أيام و11 ساعة')),
    (_english, ('Order \u2066#102923\u2069', '3 days 11 hours late')),
  ]) {
    testWidgets(
        'an order says its number and how late it is in ${language.languageCode}',
        (WidgetTester tester) async {
      expect(await _read(tester, language, late), said);
    });
  }

  testWidgets('goods that did not sell say how many they are and their worth',
      (WidgetTester tester) async {
    const InsightWords held = InsightWords(
        type: 'INVENTORY_STALE',
        body:
            '4 products have not sold in 90 days, holding AED 2,550.00 + KWD 334.305 in stock.',
        facts: <String, dynamic>{
          'product_ids': <int>[1, 2, 3, 4]
        });

    expect(await _read(tester, _arabic, held),
        ('4 منتجات', 'قيمتها \u2066AED 2,550.00 + KWD 334.305\u2069'));
  });

  testWidgets('a sentence that is not known is shown whole, as it came',
      (WidgetTester tester) async {
    const String sentence = 'شحنتان لم تتحركا منذ أسبوع.';
    const InsightWords unknown = InsightWords(
        type: 'SHIPMENT_STUCK', body: sentence, facts: <String, dynamic>{});

    final (String about, String? state) = await _read(tester, _arabic, unknown);
    expect(about, contains(sentence));
    expect(state, isNull);
  });
}
