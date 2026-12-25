import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';

import 'fake_service.dart';
import 'fixtures.dart';

/// A grant that names every part of the API this version of the app knows, at [level].
PlatformAdminProfile everythingAtLevel(int level) =>
    PlatformAdminProfile.fromJson(<String, dynamic>{
      ...fixtureData('me_with_capabilities'),
      'level': level,
      'capabilities': <String>[
        for (final PlatformCapability capability in PlatformCapability.values)
          capability.wireName
      ],
    });

/// Gives [service] an answer to each question of the daily operations, for whichever market is asked about.
void answerTheDailyOperations(FakePlatformAdminService service) {
  Map<String, dynamic> meta(String market, int total) => <String, dynamic>{
        'market': market,
        'generated_at': '2026-11-17T10:00:00Z',
        'page': 1,
        'per_page': 20,
        'total': total,
        'has_more': false,
      };

  service.onSupportIssues = (String market, int page) async =>
      PlatformAdminResult<PlatformSupportIssuePage>.success(
          PlatformSupportIssuePage.fromJson(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 31,
          'market': market,
          'subject': 'The parcel arrived open',
          'type': 'Order',
          'priority': 'warning',
          'status': 'open',
          'created_at': '2026-11-17T08:20:00Z',
        },
        <String, dynamic>{
          'id': 28,
          'market': market,
          'subject': 'Which address is on my invoice?',
          'type': 'Others',
          'priority': 'info',
          'status': 'pending',
          'assigned_to': 7,
          'created_at': '2026-11-16T12:05:00Z',
        },
      ], meta(market, 2)));

  service.onStockReviews = (String market, int page) async =>
      PlatformAdminResult<PlatformStockReviewPage>.success(
          PlatformStockReviewPage.fromJson(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 5,
          'product_id': 118,
          'seller_id': 3,
          'market': market,
          'requested_by': 4,
          'requested_at': '2026-11-17T07:00:00Z',
          'note': 'Counted twelve on the shelf, the page says three.',
          'open': true,
        },
        <String, dynamic>{
          'id': 4,
          'product_id': 96,
          'seller_id': 3,
          'market': market,
          'requested_by': 4,
          'requested_at': '2026-11-15T07:00:00Z',
          'open': false,
          'closed_at': '2026-11-16T07:00:00Z',
        },
      ], meta(market, 2)));

  service.onMarketNotes = (String market, int page) async =>
      PlatformAdminResult<PlatformMarketNotePage>.success(
          PlatformMarketNotePage.fromJson(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 2,
          'market': market,
          'written_by': 4,
          'written_at': '2026-11-17T09:00:00Z',
          'note': 'The courier collects at four this week, not at six.',
        },
      ], meta(market, 1)));

  service.onMarketSettings = (String market) async =>
      PlatformAdminResult<PlatformMarketSettingsPage>.success(
          PlatformMarketSettingsPage.fromJson(<Map<String, dynamic>>[
        <String, dynamic>{
          'setting': 'support_note',
          'means': 'A sentence shown to the help desk of this market.',
          'limit': 500,
          'set': true,
          'value': 'Answer in Arabic first.',
          'changed_by': 4,
          'changed_at': '2026-11-16T09:00:00Z',
        },
        <String, dynamic>{
          'setting': 'contact_hours',
          'means': 'When the help desk of this market answers.',
          'limit': 120,
          'set': false,
        },
      ], <String, dynamic>{
        ...meta(market, 2),
        'settings_in_scope': <String>['support_note', 'contact_hours'],
        'not_in_scope': <String, String>{
          'currency': 'decided with the company that sells in the market'
        },
      }));

  service.onSellerTaskApprovals = (String market, int page) async =>
      PlatformAdminResult<PlatformSellerTaskApprovalPage>.success(
          PlatformSellerTaskApprovalPage.fromJson(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 9,
          'market': market,
          'seller_id': 3,
          'task': 'orders',
          'means': 'The team of the shop may move its orders on.',
          'decision': PlatformSellerTaskDecision.approved,
          'decided_by': 4,
          'decided_at': '2026-11-16T09:00:00Z',
        },
        <String, dynamic>{
          'id': 8,
          'market': market,
          'seller_id': 6,
          'task': 'stock',
          'means': 'The team of the shop may change its counts.',
          'decision': PlatformSellerTaskDecision.withheld,
          'decided_by': 4,
          'decided_at': '2026-11-15T09:00:00Z',
          'note': 'Until the count of the warehouse is finished.',
        },
      ], <String, dynamic>{
        ...meta(market, 2),
        'tasks_in_scope': <String, String>{
          'orders': 'The team of the shop may move its orders on.',
          'stock': 'The team of the shop may change its counts.',
        },
        'decisions': <String>[
          PlatformSellerTaskDecision.approved,
          PlatformSellerTaskDecision.withheld
        ],
        'not_in_scope': <String, String>{
          'wallet': 'money is not delegated from here'
        },
        'enforced': true,
      }));
}
