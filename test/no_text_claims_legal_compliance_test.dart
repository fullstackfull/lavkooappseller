import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'compliance_claims.dart';

const List<String> _claims = [
  'The market is legally compliant',
  'Set the expiry date to stay tax compliant.',
  'We are a fully licensed platform operating in accordance with Syrian laws',
  'Registered and approved by the Ministry of Health',
  'متوافق مع القانون',
  'منصة مرخصة رسمياً',
  'نعمل وفقاً للقوانين النافذة',
  'مسجّلة ومعتمدة لدى وزارة الصحة',
  'La tienda cumple con la normativa de Kuwait',
  'Aprobado por el Ministerio de Salud',
  'यह स्टोर कानूनी रूप से अनुपालनशील है',
  'स्वास्थ्य मंत्रालय द्वारा अनुमोदित',
  'এই দোকান আইন মেনে চলে',
  'স্বাস্থ্য মন্ত্রণালয় কর্তৃক অনুমোদিত',
  'legally_compliant',
  'fullyCompliant',
];

const List<String> _noClaims = [
  'This storefront is not open for checkout yet.',
  'The legal documents are not approved',
  'It is not legally compliant',
  'Add your TIN, upload the certificate and set its expiry date.',
  'Approved products',
  'هذا المتجر غير متاح للشراء حتى الآن.',
  'غير متوافق مع القانون',
  'أضف رقمك الضريبي وارفع الشهادة وحدد تاريخ انتهائها.',
  'La tienda no cumple con la normativa',
  'यह स्टोर कानूनी रूप से अनुपालनशील नहीं है',
  'এই দোকান আইন মেনে চলে না',
];

/// The app records what a seller sends and approves nothing in law, so no text it ships says that a shop, a market or
/// the platform is compliant, licensed or approved by an authority: it says what the seller has to do.
void main() {
  test('a sentence that claims compliance is seen in every language', () {
    for (final sentence in _claims) {
      expect(claimsOfComplianceIn(sentence), isNotEmpty, reason: sentence);
    }
  });

  test('a refusal, a denial and an instruction claim nothing', () {
    for (final sentence in _noClaims) {
      expect(claimsOfComplianceIn(sentence), isEmpty, reason: sentence);
    }
  });

  test('no text of a language file claims compliance', () {
    final List<File> files = Directory('assets/language')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.json'))
        .toList();
    expect(files, hasLength(greaterThanOrEqualTo(2)));

    final List<String> claims = [
      for (final file in files)
        for (final text
            in (json.decode(file.readAsStringSync()) as Map<String, dynamic>)
                .entries)
          if (claimsOfComplianceIn('${text.key} . ${text.value}').isNotEmpty)
            '${file.path} ${text.key}: ${text.value}',
    ];

    expect(claims, isEmpty, reason: claims.join('\n'));
  });
}
