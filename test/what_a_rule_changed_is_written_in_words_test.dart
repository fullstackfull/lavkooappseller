import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/automation_widgets.dart';

import 'support/a_page_with_words.dart';

AutomationActivityModel _did(
        String action, Map<String, Object> before, Map<String, Object> after) =>
    AutomationActivityModel.fromJson(<String, dynamic>{
      'id': 1,
      'rule_id': 1,
      'action': action,
      'subject_id': 9,
      'subject_label': 'شامبو',
      'status': 'applied',
      'before': before,
      'after': after,
    });

void main() {
  testWidgets(
      'a seller reads what a rule did to a product and not the names of its columns',
      (WidgetTester tester) async {
    await openWithWords(
        tester,
        Scaffold(
            body: ListView(children: <Widget>[
          AutomationActivityTileWidget(
              activity: _did('hide_listing', <String, Object>{'status': 1},
                  <String, Object>{'status': 0})),
          AutomationActivityTileWidget(
              activity: _did('set_discount', <String, Object>{
            'discount': 0,
            'discount_type': 'flat'
          }, <String, Object>{
            'discount': 12.0,
            'discount_type': 'percent',
            'price_after_discount': 44
          })),
        ])));

    final String written = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((RichText text) => text.text.toPlainText())
        .join('\n');
    expect(written, contains('معروض في المتجر'));
    expect(written, contains('مخفي من المتجر'));
    expect(written, contains('دون خصم'));
    expect(written, contains('12 %'));
    expect(written, isNot(contains('status')));
    expect(written, isNot(contains('discount')));
  });
}
