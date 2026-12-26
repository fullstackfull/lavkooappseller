import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';

import 'support/contract.dart';

/// What the backend answers about the daily management and the themes, by its own files. The screens' tests read the
/// answers that go well; these are the refusals, and the list of files, so that a new one is not left unread.
void main() {
  PlatformAdminFailure refusal(String name) =>
      PlatformAdminFailure.fromResponse(
          statusCode: contractStatus('daily-management/$name'),
          body: contractBody('daily-management/$name'));

  test('the directory holds exactly the answers these tests read', () {
    final List<String> files =
        Directory('test/platform_admin/contract/daily-management')
            .listSync()
            .map((FileSystemEntity file) =>
                file.uri.pathSegments.last.replaceAll('.json', ''))
            .toList()
          ..sort();

    expect(files, <String>[
      'banners',
      'campaign_drafts',
      'coupon_drafts',
      'coupons',
      'error_coupon_changed',
      'error_invalid_body',
      'error_level_not_allowed',
      'error_not_possible',
      'error_panel_permission_missing',
      'error_product_price_changed',
      'error_product_stock_changed',
      'error_step_up_required_sooner',
      'error_stock_is_below_what_is_held',
      'error_theme_draft_changed',
      'error_theme_draft_not_found',
      'error_theme_version_changed',
      'market_readiness',
      'offer',
      'offers',
      'order_step',
      'own_product',
      'own_product_figures',
      'own_products',
      'product_set',
      'product_sets',
      'theme_change',
      'theme_draft',
      'theme_look',
      'theme_parts',
      'theme_pictures',
      'theme_preview',
      'theme_publication',
      'theme_section',
      'theme_starts',
      'theme_versions',
      'themes',
    ]);
  });

  test('every refusal is told from the others', () {
    expect(
      <String, PlatformAdminFailureKind>{
        for (final String name in <String>[
          'error_coupon_changed',
          'error_product_price_changed',
          'error_product_stock_changed',
          'error_step_up_required_sooner',
          'error_stock_is_below_what_is_held',
          'error_theme_version_changed',
          'error_invalid_body',
          'error_level_not_allowed',
          'error_not_possible',
          'error_panel_permission_missing',
          'error_theme_draft_changed',
          'error_theme_draft_not_found',
        ])
          name: refusal(name).kind,
      },
      <String, PlatformAdminFailureKind>{
        'error_coupon_changed': PlatformAdminFailureKind.changedMeanwhile,
        'error_product_price_changed':
            PlatformAdminFailureKind.changedMeanwhile,
        'error_product_stock_changed':
            PlatformAdminFailureKind.changedMeanwhile,
        'error_step_up_required_sooner':
            PlatformAdminFailureKind.stepUpRequired,
        'error_stock_is_below_what_is_held':
            PlatformAdminFailureKind.notPossible,
        'error_theme_version_changed':
            PlatformAdminFailureKind.changedMeanwhile,
        'error_invalid_body': PlatformAdminFailureKind.invalidFields,
        'error_level_not_allowed': PlatformAdminFailureKind.levelNotAllowed,
        'error_not_possible': PlatformAdminFailureKind.notPossible,
        'error_panel_permission_missing':
            PlatformAdminFailureKind.panelPermissionMissing,
        'error_theme_draft_changed': PlatformAdminFailureKind.themeDraftChanged,
        'error_theme_draft_not_found': PlatformAdminFailureKind.notFound,
      },
    );
  });

  test(
      'a refused form keeps the names of its fields, and a rule that stood in the way keeps its word',
      () {
    expect(refusal('error_invalid_body').fields,
        containsAll(<String>['code', 'discount', 'expire_date']));
    expect(
        refusal('error_not_possible').reason, 'theme_draft_is_there_already');
  });

  test('a reason that is not a word of the API is not kept', () {
    final PlatformAdminFailure failure = PlatformAdminFailure.fromResponse(
        statusCode: 409,
        body: <String, Object?>{
          'errors': <Object?>[
            <String, Object?>{
              'code': 'not_possible',
              'reason': 'SQLSTATE[23000]: Duplicate entry'
            }
          ]
        });

    expect(failure.kind, PlatformAdminFailureKind.notPossible);
    expect(failure.reason, isNull);
  });
}
