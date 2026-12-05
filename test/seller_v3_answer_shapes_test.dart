import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// K-V1.3, the app half: a change to a seller v3 answer cannot pass unnoticed HERE.
///
/// The seventeen `*_contract_test.dart` files in this folder each parse a payload a person captured from a running backend and
/// pasted into the test. They are worth having -- they pin what each model does with a real answer -- but they can only notice a
/// change to the APP. The server could rename a key tomorrow and every one of them would stay green, because the payload they
/// read is a string in this repository and not something the server said.
///
/// So the fixtures under `test/fixtures/seller_v3_shapes` are not written here. They are rendered by
/// `tests/Feature/SellerV3/AnswerShapesTest` in `fullstackfull/lavkoo`, against a real database and a real engine, and carried
/// across unchanged by `tool/sync_seller_v3_shapes.sh`. Each holds the SHAPE of one answer: every key path and the type at each,
/// and not one value.
///
/// Three things are checked, and they fail for three different reasons:
///
/// 1. **The copy is the server's.** The manifest lists exactly the files that are here, each file names the endpoint it belongs
///    to, and `SOURCE.txt` names the backend commit it came from. A file edited or added by hand on this side is red.
/// 2. **The contract is the one the app was written against.** `seller_v3_expected_keys.json` is this repository's own record of
///    the key paths each answer carried when the app was last read against it. When the server moves a key the next sync changes
///    the shape and not this record, so the test is red and NAMES the path. Whoever accepts the change fixes the app's reading
///    of it and refreshes the record in the same commit. That is the step that was missing: there was nowhere for the app to say
///    "this is the answer I was built for".
/// 3. **Every key the app reads is one the server answers.** Each bound model's source is read for its `json['...']` keys, and
///    each must be answered by one of the endpoints that model serves -- or be excused, in ONE OF TWO LISTS that mean opposite
///    things. `noRowOfThatKind` means the backend's test world has no row of that kind (no API key, no alert, no brand claim, no
///    second currency): the world could grow one, and when it does, a test here refuses the excuse so the key gets checked.
///    `neverAnswered` means the server CANNOT answer this key, by a decision rather than by a gap -- a column in `User::$hidden`,
///    a key the app reads at a nesting level the answer does not have -- so a key moving INTO the answer is the defect, and the
///    test for that list says so instead of telling you to relax it. A key renamed on the server leaves the answer and is then in
///    neither place, so this fails.
///
/// What it does not do, part one: check 3 matches key NAMES and not key PATHS. A bound class is read for the keys it asks for,
/// with nothing to say where in the tree that class sits, so a key the app reads at the wrong NESTING LEVEL passes as long as
/// some part of the answer carries that name. `order_model.dart`'s `Customer` reads `delivery_man`, which no customer object
/// anywhere nests and which is always null for it, and check 3 is satisfied because the order ABOVE the customer has a key of
/// that name. Closing it means recording each binding's path prefix, which is a bigger change than this one and is written down
/// rather than attempted: a name-level check that is honest about being name-level is worth more than a path-level check that
/// quietly guesses prefixes.
///
/// What it does not do, part two: nothing here reaches the backend, so a copy nobody synced is a copy this suite cannot tell is
/// stale. `SOURCE.txt` makes it recognisable and no more. Closing that needs a cross-repository read from CI, which is an owner
/// decision; the options are written down in the backend's `docs/gcc/seller-v3-shapes/README.md`.
void main() {
  final Directory shapes = Directory('test/fixtures/seller_v3_shapes');
  final Map<String, dynamic> manifest =
      jsonDecode(File('${shapes.path}/MANIFEST.json').readAsStringSync())
          as Map<String, dynamic>;
  final Map<String, dynamic> expected = jsonDecode(
          File('test/fixtures/seller_v3_expected_keys.json').readAsStringSync())
      as Map<String, dynamic>;

  final List<String> recorded = shapes
      .listSync()
      .whereType<File>()
      .map((File file) => file.uri.pathSegments.last)
      .where((String name) => name.endsWith('.json') && name != 'MANIFEST.json')
      .toList()
    ..sort();

  group('the vendored copy of the seller v3 answer shapes', () {
    test('is exactly what the backend manifest lists', () {
      final List<String> listed =
          ((manifest['files'] as Map<String, dynamic>).keys.toList())..sort();

      expect(recorded, listed,
          reason:
              'a shape added or removed by hand here: re-run tool/sync_seller_v3_shapes.sh against a lavkoo checkout');
    });

    test(
        'says which backend commit it came from, so a stale copy can be recognised',
        () {
      final String source =
          File('${shapes.path}/SOURCE.txt').readAsStringSync();
      final RegExpMatch? commit =
          RegExp(r'backend commit: ([0-9a-f]{40})').firstMatch(source);

      expect(commit, isNotNull,
          reason: 'SOURCE.txt must name the backend commit: $source');
      expect(source, contains('copied files:   ${recorded.length}'),
          reason:
              'SOURCE.txt counts a different number of files than are here');
    });

    test('is not empty, and every file names the endpoint it belongs to', () {
      expect(recorded.length, greaterThan(25),
          reason: 'the sync copied almost nothing');

      for (final String name in recorded) {
        final Map<String, dynamic> shape =
            jsonDecode(File('${shapes.path}/$name').readAsStringSync())
                as Map<String, dynamic>;

        expect(
            RegExp(r'^(GET|POST|PUT|DELETE) /api/v3/seller/')
                .hasMatch(shape['endpoint'] as String),
            isTrue,
            reason:
                '$name does not name a seller v3 endpoint: ${shape['endpoint']}');
        expect(shape['shape'], isNotNull, reason: '$name carries no shape');
      }
    });
  });

  group('the contract the app was written against', () {
    test('covers exactly the answers that were synced', () {
      final List<String> named = (expected.keys.toList())..sort();

      expect(
          named,
          recorded
              .map((String name) => name.substring(0, name.length - 5))
              .toList(),
          reason:
              'an answer was added or removed on the server: read it, then refresh '
              'test/fixtures/seller_v3_expected_keys.json in the same commit');
    });

    for (final String file in recorded) {
      final String endpoint = file.substring(0, file.length - 5);

      test('$endpoint answers the key paths the app was read against', () {
        final Map<String, dynamic> shape =
            jsonDecode(File('${shapes.path}/$file').readAsStringSync())
                as Map<String, dynamic>;
        final List<String> now = _pathsOf(shape['shape'])..sort();
        final List<String> then = ((expected[endpoint] as List<dynamic>)
            .cast<String>()
            .toList())
          ..sort();

        expect(now, then,
            reason:
                'the server has moved a key of $endpoint. Say which screen reads it, fix the app\'s reading of it, '
                'and refresh test/fixtures/seller_v3_expected_keys.json in the same commit.');
      });
    }
  });

  group('every key the app reads is one the server answers', () {
    for (final _Binding binding in _bindings) {
      test('${binding.screen}: ${binding.model.split('/').last}', () {
        final Set<String> answered = <String>{};
        for (final String endpoint in binding.endpoints) {
          final Map<String, dynamic> shape = jsonDecode(
                  File('${shapes.path}/$endpoint.json').readAsStringSync())
              as Map<String, dynamic>;
          answered.addAll(_keyNamesOf(shape['shape']));
        }

        final List<String> read = RegExp(r'''json\[['"]([^'"]+)['"]\]''')
            .allMatches(_sourceFor(binding))
            .map((RegExpMatch match) => match.group(1)!)
            .toSet()
            .toList()
          ..sort();

        expect(read, isNotEmpty,
            reason: binding.classes == null
                ? '${binding.model} reads no json key: has it moved?'
                : '${binding.model} classes ${binding.classes!.join(', ')} read no json key: has the parsing moved out of them?');

        final List<String> unanswered = read
            .where((String key) =>
                !answered.contains(key) &&
                !binding.noRowOfThatKind.contains(key) &&
                !binding.neverAnswered.containsKey(key))
            .toList();

        expect(unanswered, isEmpty,
            reason:
                '${binding.model} reads ${unanswered.join(', ')}, which no answer of '
                '${binding.endpoints.join(', ')} carries. Either the server renamed it -- fix the app -- or the backend test '
                'world has no row of that kind, in which case add it to noRowOfThatKind with the reason.');
      });

      test(
          '${binding.screen}: nothing is excused that the server does in fact answer',
          () {
        final Set<String> answered = <String>{};
        for (final String endpoint in binding.endpoints) {
          final Map<String, dynamic> shape = jsonDecode(
                  File('${shapes.path}/$endpoint.json').readAsStringSync())
              as Map<String, dynamic>;
          answered.addAll(_keyNamesOf(shape['shape']));
        }

        final List<String> excusedButAnswered = binding.noRowOfThatKind
            .where((String key) => answered.contains(key))
            .toList();

        expect(excusedButAnswered, isEmpty,
            reason:
                'the backend world now answers ${excusedButAnswered.join(', ')} for ${binding.endpoints.join(', ')}: '
                'take them out of noRowOfThatKind so the key is checked rather than excused');
      });

      if (binding.neverAnswered.isNotEmpty) {
        test(
            '${binding.screen}: nothing the server must never answer has started being answered',
            () {
          final Set<String> answered = <String>{};
          for (final String endpoint in binding.endpoints) {
            final Map<String, dynamic> shape = jsonDecode(
                    File('${shapes.path}/$endpoint.json').readAsStringSync())
                as Map<String, dynamic>;
            answered.addAll(_keyNamesOf(shape['shape']));
          }

          final List<String> nowAnswered = binding.neverAnswered.keys
              .where((String key) => answered.contains(key))
              .toList();

          expect(nowAnswered, isEmpty,
              reason: nowAnswered
                  .map((String key) =>
                      '${binding.endpoints.join(', ')} now answers "$key", which this binding records as a key the server '
                      'cannot answer: ${binding.neverAnswered[key]}. Read that reason before touching this list. If the key '
                      'is withheld on purpose then the SERVER change is the defect and this is the test catching it -- a '
                      'hidden column reaching a seller-facing payload is a leak, not a widening. Only if the reason has '
                      'genuinely stopped being true does the entry come out.')
                  .join(' '));
        });
      }
    }
  });
}

/// Every key path of a shape, and the type at each: `summary.buckets.available: int`.
List<String> _pathsOf(dynamic shape, [String prefix = '']) {
  if (shape is! Map) {
    return <String>[prefix.isEmpty ? shape.toString() : '$prefix: $shape'];
  }

  final List<String> paths = <String>[];
  shape.forEach((dynamic key, dynamic value) {
    paths.addAll(_pathsOf(value, prefix.isEmpty ? '$key' : '$prefix.$key'));
  });

  return paths;
}

/// The key NAMES a shape carries, at any depth, without the notations that are not keys.
Set<String> _keyNamesOf(dynamic shape) {
  if (shape is! Map) {
    return <String>{};
  }

  final Set<String> names = <String>{};
  shape.forEach((dynamic key, dynamic value) {
    final String name = '$key';
    if (name != '[]' && name != '(or)') {
      names.add(name.endsWith('?') ? name.substring(0, name.length - 1) : name);
    }
    names.addAll(_keyNamesOf(value));
  });

  return names;
}

/// One screen's model, the answers it is fed, and the keys it reads that the backend's test world cannot produce a row for.
/// The source a binding reads its keys from: the whole file, or only the classes it names.
///
/// Classes are found by a `class Name` at the start of a line, which is how every model file in this app is written, and a class's
/// segment runs to the next such line. A named class that is NOT in the file throws rather than matching nothing, so renaming a
/// class cannot quietly turn a binding off -- which is the failure mode that would make scoping worse than no scoping at all.
String _sourceFor(_Binding binding) {
  final String source = File(binding.model).readAsStringSync();
  final List<String>? wanted = binding.classes;
  if (wanted == null) {
    return source;
  }

  final List<RegExpMatch> declarations =
      RegExp(r'^(?:abstract\s+)?class\s+(\w+)', multiLine: true)
          .allMatches(source)
          .toList();
  final Map<String, String> bodies = <String, String>{};
  for (int i = 0; i < declarations.length; i++) {
    final int end =
        i + 1 < declarations.length ? declarations[i + 1].start : source.length;
    bodies[declarations[i].group(1)!] =
        source.substring(declarations[i].start, end);
  }

  final List<String> missing =
      wanted.where((String name) => !bodies.containsKey(name)).toList();
  if (missing.isNotEmpty) {
    throw StateError(
        '${binding.model} has no class ${missing.join(', ')}. Renamed, or moved to another file? Point the binding at the class '
        'that reads this answer; do not drop the scope, which would silently bind the whole file.');
  }
  return wanted.map((String name) => bodies[name]!).join('\n');
}

class _Binding {
  const _Binding({
    required this.screen,
    required this.model,
    required this.endpoints,
    required this.noRowOfThatKindReason,
    required this.noRowOfThatKind,
    this.classes,
    this.neverAnswered = const <String, String>{},
  });

  final String screen;
  final String model;
  final List<String> endpoints;
  final String noRowOfThatKindReason;
  final List<String> noRowOfThatKind;

  /// The classes inside [model] whose keys this binding is about, or null for the whole file.
  ///
  /// A model file here often holds a dozen classes serving a dozen different endpoints: `product_model.dart` holds eighteen and
  /// reads about 150 keys, of which one endpoint answers 52. Binding such a file WHOLE would need a hundred entries in
  /// [noRowOfThatKind] -- which would turn the excuse list into the way of ignoring the check that it exists to prevent. Naming the
  /// classes keeps the check sharp instead: the row model is bound, its neighbours are left for their own endpoints.
  final List<String>? classes;

  /// Keys this answer CANNOT carry, each with the reason -- the other kind of excuse, and the opposite of [noRowOfThatKind].
  ///
  /// [noRowOfThatKind] is a gap in the backend's test world: the world could grow that row, and when it does, the test above
  /// refuses the excuse so the key starts being checked. That advice is exactly WRONG for a key the server withholds on purpose.
  /// If `cm_firebase_token` ever appeared in an answer that embeds a customer, the right response is not to take the excuse out
  /// so the key is checked -- it is to go and look at why a column in `User::$hidden` reached a seller-facing payload. So the two
  /// live in separate lists with separate tests, and this one is a map because a shared sentence cannot be true of two keys that
  /// are unanswerable for two different reasons.
  final Map<String, String> neverAnswered;
}

const List<_Binding> _bindings = <_Binding>[
  _Binding(
    screen: 'the account, line by line',
    model: 'lib/features/statement/domain/models/statement_models.dart',
    endpoints: <String>['seller-center-statement'],
    noRowOfThatKindReason:
        'the multi-currency block, which only a shop whose ledger holds two currencies is answered',
    noRowOfThatKind: <String>[
      'buckets_by_currency',
      'currency_code',
      'range_by_currency',
      'totals_refused_because',
    ],
  ),
  _Binding(
    screen: 'the returns',
    model: 'lib/features/returns/domain/models/return_models.dart',
    endpoints: <String>['seller-center-returns', 'seller-center-return'],
    noRowOfThatKindReason:
        'a return whose refund has a ledger line of its own; the world has the return and not the line',
    noRowOfThatKind: <String>[
      'credit',
      'debit',
      'description',
      'entry_type',
    ],
  ),
  _Binding(
    screen: 'who the caller is, and the trail',
    model: 'lib/features/security/domain/models/security_models.dart',
    endpoints: <String>[
      'seller-center-security-me',
      'seller-center-security-audit'
    ],
    noRowOfThatKindReason:
        'an API key, a webhook endpoint, a staff member and a sign-in attempt: the world has the owner and none of those rows',
    noRowOfThatKind: <String>[
      'attempts',
      'consecutive_failures',
      'disabled_reason',
      'email',
      'error',
      'event',
      'events',
      'expires_at',
      'last_failure_at',
      'last_login_at',
      'last_success_at',
      'last_used_at',
      'last_used_ip',
      'name',
      'never_called',
      'next_attempt_at',
      'prefix',
      'response_body',
      'response_code',
      'revoked_at',
      'scopes',
      'seller_role_id',
      'signed_in',
      'staff_count',
      'status',
      'type',
      'url',
      'usable',
      'webhook_id',
    ],
  ),
  _Binding(
    screen: 'the stock',
    model: 'lib/features/inventory/domain/models/inventory_models.dart',
    endpoints: <String>[
      'seller-center-inventory-movements',
      'seller-center-inventory-overview',
      'seller-center-inventory-warehouses'
    ],
    noRowOfThatKindReason:
        'a batch with an expiry, which only a shop that keeps batches has',
    noRowOfThatKind: <String>[
      'batch_number',
      'expiry_date',
      'quantity',
    ],
  ),
  _Binding(
    screen: 'the books and the price floor',
    model:
        'lib/features/finance_control/domain/models/finance_control_models.dart',
    endpoints: <String>[
      'seller-center-finance-reconciliation',
      'seller-center-finance-pricing-policy'
    ],
    noRowOfThatKindReason:
        'a price change and a commission rule; the world has the policy and neither of those rows',
    noRowOfThatKind: <String>[
      'actor_name',
      'commission_amount',
      'commissionable_amount',
      'created_at',
      'delta',
      'discount_per_unit',
      'effective_rate_percent',
      'excludes',
      'id',
      'is_first_price',
      'new_price',
      'previous_price',
      'product',
      'product_id',
      'quantity',
      'reason',
      'rule',
      'seller_receives',
      'unit_price',
    ],
  ),
  _Binding(
    screen: 'the automation',
    model: 'lib/features/automation/domain/models/automation_models.dart',
    endpoints: <String>[
      'seller-center-automation-catalogue',
      'seller-center-automation-rules'
    ],
    noRowOfThatKindReason:
        'a run of a rule: the world has the rule and has never fired it',
    noRowOfThatKind: <String>[
      'after',
      'before',
      'capped',
      'failed_count',
      'finished_at',
      'matched',
      'matched_count',
      'message',
      'outcome',
      'reverted_at',
      'revertible',
      'rule_id',
      'skipped_count',
      'subject_id',
      'subject_label',
      'subjects',
      'will_apply',
    ],
  ),
  _Binding(
    screen: 'the reports',
    model: 'lib/features/reports/domain/models/report_models.dart',
    endpoints: <String>[
      'seller-center-reports-orders',
      'seller-center-reports-products',
      'seller-center-reports-stock'
    ],
    noRowOfThatKindReason:
        'the multi-currency totals block and a product line of the order report',
    noRowOfThatKind: <String>[
      'product_id',
      'total_amount',
      'total_quantity',
      'totals_by_currency',
    ],
  ),
  _Binding(
    screen: 'the payouts',
    model: 'lib/features/seller_center/domain/models/payout_models.dart',
    endpoints: <String>['seller-center-payouts'],
    noRowOfThatKindReason:
        'a payout request row and the multi-currency block; the world has the balance and no request',
    noRowOfThatKind: <String>[
      'amount',
      'balances_by_currency',
      'created_at',
      'currency',
      'id',
      'method',
      'reference',
      'status',
      'totals_refused_because',
    ],
  ),
  _Binding(
    screen: 'the shop overview',
    model: 'lib/features/seller_center/domain/models/seller_center_models.dart',
    endpoints: <String>['seller-center-overview'],
    noRowOfThatKindReason: 'an open alert and the multi-currency block',
    noRowOfThatKind: <String>[
      'actual_value',
      'balances_by_currency',
      'cleared_at',
      'created_at',
      'id',
      'metric',
      'opened_at',
      'over_the_line',
      'processing_window_hours',
      'threshold',
      'thresholds',
      'totals_refused_because',
    ],
  ),
  _Binding(
    screen: 'the control tower',
    model: 'lib/features/control_tower/domain/models/control_tower_models.dart',
    endpoints: <String>[
      'seller-center-control-tower-briefing',
      'seller-center-action-center'
    ],
    noRowOfThatKindReason:
        'an alert, a section and an action; the briefing of a quiet day carries none',
    noRowOfThatKind: <String>[
      'action_key',
      'action_params',
      'affected_count',
      'body',
      'category',
      'count',
      'dismissible',
      'due_at',
      'entity_id',
      'entity_type',
      'escalation_level',
      'first_detected_at',
      'health',
      'id',
      'impact',
      'impact_score',
      'is_overdue',
      'open',
      'resolution_type',
      'resolved_at',
      'sections',
      'severity',
      'state',
      'status',
      'title',
      'type',
    ],
  ),
  _Binding(
    screen: 'the bulk jobs',
    model: 'lib/features/bulk_jobs/domain/models/bulk_job_models.dart',
    endpoints: <String>['seller-center-bulk-jobs', 'seller-center-bulk-job'],
    noRowOfThatKindReason: 'a job that failed, and the product a failure names',
    noRowOfThatKind: <String>[
      'message',
      'name',
      'product_id',
      'reason',
    ],
  ),
  _Binding(
    screen: 'the brand claims',
    model: 'lib/features/brand_claims/domain/models/brand_claim_models.dart',
    endpoints: <String>['seller-center-brand-claims'],
    noRowOfThatKindReason: 'a claim: the world has made none',
    noRowOfThatKind: <String>[
      'brand_id',
      'brand_name',
      'claim_status',
      'claim_type',
      'document_type',
      'documents',
      'entitles',
      'expires_at',
      'id',
      'is_editable',
      'is_pending',
      'may_list',
      'original_name',
      'products',
      'review_note',
      'statement',
      'status',
    ],
  ),
  // The shop, which had NO binding at all until the server's recorded answer could carry its columns. `shop_model.dart` has always
  // read thirty keys of `shop-info` -- address, contact, image, banner, setup_guide_app, tax_identification_number, tin_expire_date,
  // temporary_close and the whole vacation block among them -- and not one of them was in the recorded shape, because the backend's
  // test world declared five columns of a twenty-nine column table. So neither direction of this contract covered this screen: the
  // server could have stopped answering any of those keys and nothing here would have gone red.
  // The product row, which product-list and pos-product-list both answer and which nothing was watching. Scoped to `Product`
  // because `product_model.dart` holds eighteen classes serving many endpoints: bound whole it reads ~150 keys, of which these two
  // answer 52, and the other ~98 would have to be excused -- which is the excuse list becoming the way of ignoring the check.
  _Binding(
    screen: 'the product row',
    model: 'lib/features/product/domain/models/product_model.dart',
    classes: <String>['Product'],
    endpoints: <String>['product-list', 'pos-product-list'],
    noRowOfThatKindReason:
        'relations and sort-conditional aggregates this endpoint never loads, plus one key no product answer carries at all. '
        '`ProductController::list()` eager-loads only `clearanceSale` and counts `reviews`, so `brand`, `category`, `seo_info`, '
        '`tags`, `tax_vats` and the two digital-product name lists are never `with()`ed here and cannot appear whatever rows exist. '
        '`rating` arrives only under the `withAvg` on the most-favorite sort, and `average_review` and `total_qty_sold` only under '
        'the best-selling counts -- sorts the recording does not drive. `tax_ids` is not a product key anywhere in seller v3: on the '
        'backend that name exists only as a cart item\'s `applied_tax_ids`. Two of these are read unguarded -- '
        '`json[\'average_review\'].toString()` and `int.tryParse(json[\'total_qty_sold\'].toString())` -- which is safe only '
        'because Dart lets you call toString() on null; they yield "null" and 0 rather than throwing.',
    noRowOfThatKind: <String>[
      'average_review',
      'brand',
      'category',
      'digital_product_authors_names',
      'digital_product_publishing_house_names',
      'rating',
      'seo_info',
      'tags',
      'tax_ids',
      'tax_vats',
      'total_qty_sold',
    ],
  ),
  // The order row, which `order-list` and `order-detail` both answer and which nothing was watching either. Scoped to
  // `OrderModel` and `Order` because `order_model.dart` holds eight classes: the two bound here read 51 keys and these two
  // answers carry every one of them, while the other six -- `Customer`, `BillingAddressData`, `Shipping`, `OfflinePayments`,
  // `OfflinePaymentsEdit`, `PaymentInfo` -- read 32 more, of which 25 belong to rows these answers do not nest (a saved address,
  // a bank account on an offline payment, a courier's own record, a shipment method). Binding the file whole would need those 25
  // in `noRowOfThatKind`, which is the excuse list becoming the way of ignoring the check; each of the six is a binding of its
  // own, against the endpoint that does nest it, and is named as still owed on the K-V1.3 row.
  _Binding(
    screen: 'the order row',
    model: 'lib/features/order/domain/models/order_model.dart',
    classes: <String>['OrderModel', 'Order'],
    endpoints: <String>['order-list', 'order-detail'],
    noRowOfThatKindReason:
        'nothing: all 51 keys these two classes read are keys the two answers carry. `OrderController::list()` answers '
        '`\$orders->items()` and `detail()` a bare model, so the row is the whole `orders` record -- and the backend change this '
        'binding came with widened that table\'s fixture from 36 recorded columns to all 58 the model declares, which is what '
        'makes the list empty rather than long',
    noRowOfThatKind: <String>[],
  ),
  // The customer nested inside that order row, which the same two answers carry and which nothing was watching either. Scoped to
  // `Customer` because that class is the only one of the file's eight that parses this object, and it parses only this one: the
  // `customer` of `refund-list`, `refund-single-item`, a chat and a message is `chat_model.dart`'s own `Customer`, and a review's
  // is `product_model.dart`'s, each a binding of its own against its own endpoint.
  //
  // 18 of the 19 keys it reads are answered. The one that is not is `cm_firebase_token`, and it is not a gap in the test world
  // but a column the server hides on purpose, which is what `neverAnswered` is for -- the first binding to need it.
  //
  // One thing WORTH KNOWING and deliberately NOT turned into an excuse: `Customer` also reads `delivery_man`, and
  // `App\Models\User` has no `deliveryMan` relation of any kind, so no answer nests a delivery man inside a customer. The
  // order's own `delivery_man` is a SIBLING of `customer`, and `Order` already parses it there, so this read is always null. It
  // needs no entry in either list, because the check matches key NAMES and not key PATHS, and `delivery_man` is a name these two
  // answers carry -- one level up. Writing it into `neverAnswered` was tried first and the test for that list rejected it, which
  // is the list working: an excuse is only for a key the answer does not carry at all. The limit this exposes is stated in the
  // header above rather than papered over here.
  _Binding(
    screen: 'the customer on an order',
    model: 'lib/features/order/domain/models/order_model.dart',
    classes: <String>['Customer'],
    endpoints: <String>['order-list', 'order-detail'],
    noRowOfThatKindReason:
        'nothing: there is no row this world lacks. The backend change this binding came with widened the `users` fixture from 5 '
        'recorded columns to all 21 the answer carries, so every key that CAN be answered is',
    noRowOfThatKind: <String>[],
    neverAnswered: <String, String>{
      'cm_firebase_token':
          '`User::\$hidden` names it, with a comment on that property naming THIS answer as the reason -- "never serialize '
              'these into API payloads that embed a customer (delivery-man and seller apps receive whole orders with their '
              'customer)". The app parses a push token it is never sent and never will be; the read is dead and harmless, and the '
              'day it stops being dead is the day a customer\'s push token reaches every seller who sold to them',
    },
  ),
  _Binding(
    screen: 'the shop',
    model: 'lib/features/shop/domain/models/shop_model.dart',
    endpoints: <String>['shop-info'],
    noRowOfThatKindReason:
        'nothing: every key this model reads is one shop-info answers, which is the point of the backend change that came with this binding',
    noRowOfThatKind: <String>[],
  ),
  _Binding(
    screen: 'the shop\'s vacation',
    model: 'lib/features/shop/domain/models/vacation_model.dart',
    endpoints: <String>['shop-info'],
    noRowOfThatKindReason:
        'nothing: the five vacation keys are answered, though the test world leaves their values unset because dates on an open shop '
        'are a state production does not mean',
    noRowOfThatKind: <String>[],
  ),
];
