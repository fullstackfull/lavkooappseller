import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_session_holder.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_token_store.dart';

/// Holds the platform session, and is the only thing that does.
///
/// It talks only to [PlatformAdminApiClient] and [PlatformAdminTokenStore]. It has
/// no seller repository, no seller client and no seller storage, so signing in
/// here cannot start a seller session and signing out cannot end one.
///
/// A token the server refuses is dropped on the spot, here, so that no path of
/// the app can go on using a session that is over. Nothing is sent without a
/// token except the sign-in.
class PlatformAdminRepository implements PlatformAdminRepositoryInterface, PlatformAdminSessionHolder {
  final PlatformAdminApiClient apiClient;
  final PlatformAdminTokenStore tokenStore;
  final DateTime Function() _now;

  String? _token;

  PlatformAdminRepository({required this.apiClient, required this.tokenStore, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  @override
  Future<PlatformAdminResult<PlatformAdminSignInStep>> signIn({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final PlatformAdminResult<PlatformAdminReply> result = await apiClient.post(
      '/auth/login',
      body: <String, Object?>{'email': email, 'password': password, 'device_name': deviceName},
    );
    final PlatformAdminResult<PlatformAdminSignInStep> shaped = _shaped(result, (PlatformAdminReply reply) {
      return reply.data is Map ? PlatformAdminSignInStep.fromJson(PlatformJson.map(reply.data)) : null;
    });
    final PlatformAdminSignInStep? step = shaped.value;

    // A refusal, or a challenge: no session exists yet, so there is nothing to keep.
    if (step is! PlatformAdminSessionOpened) return shaped;

    final PlatformAdminFailure? failure = await _open(step.signIn);
    return failure == null ? shaped : PlatformAdminResult<PlatformAdminSignInStep>.failure(failure);
  }

  @override
  Future<PlatformAdminResult<PlatformAdminSignIn>> signInWithSecondFactor({
    required String challenge,
    required PlatformAdminMfaMethod method,
    required String code,
  }) async {
    final PlatformAdminResult<PlatformAdminReply> result = await apiClient.post(
      '/auth/mfa',
      body: <String, Object?>{
        'challenge': challenge,
        switch (method) {
          PlatformAdminMfaMethod.totp => 'code',
          PlatformAdminMfaMethod.recoveryCode => 'recovery_code',
        }: code,
      },
    );
    final PlatformAdminResult<PlatformAdminSignIn> shaped = _shaped(result, (PlatformAdminReply reply) {
      return reply.data is Map ? PlatformAdminSignIn.fromJson(PlatformJson.map(reply.data)) : null;
    });
    final PlatformAdminSignIn? signIn = shaped.value;
    if (signIn == null) return shaped;

    final PlatformAdminFailure? failure = await _open(signIn);
    return failure == null ? shaped : PlatformAdminResult<PlatformAdminSignIn>.failure(failure);
  }

  @override
  Future<PlatformAdminResult<PlatformStepUp>> stepUp({
    required PlatformAdminMfaMethod method,
    required String code,
  }) =>
      _authenticated<PlatformStepUp>(
        (String token) => apiClient.post(
          '/auth/step-up',
          bearerToken: token,
          // The body of the second sign-in step without its challenge: the token
          // says whose session is being stepped up, so there is nothing to name.
          body: <String, Object?>{
            switch (method) {
              PlatformAdminMfaMethod.totp => 'code',
              PlatformAdminMfaMethod.recoveryCode => 'recovery_code',
            }: code,
          },
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformStepUp.fromJson(PlatformJson.map(reply.data)) : null,
        // A wrong, replayed or mistyped code is answered with the SAME
        // `401 platform_admin_auth` a dead token is, because the server does not
        // say which failed -- and the token cannot be the one that failed here,
        // since the middleware that reads it is what let this request through.
        // Dropping the session on it would sign an admin out for mistyping a
        // digit; keeping it costs one wrong message if the token really has
        // died, and the next ordinary call ends the session then.
        endsSessionOnRefusal: false,
      );

  @override
  Future<PlatformAdminResult<PlatformAdminProfile?>> restore() async {
    final StoredPlatformSession? stored = await tokenStore.read();
    if (stored == null) return const PlatformAdminResult<PlatformAdminProfile?>.success(null);

    final DateTime? expiresAt = stored.expiresAt;
    if (expiresAt != null && !expiresAt.isAfter(_now())) {
      await _forget();
      return const PlatformAdminResult<PlatformAdminProfile?>.failure(PlatformAdminFailure.unauthenticated());
    }

    _token = stored.token;
    return _authenticated<PlatformAdminProfile?>(
        (String token) => apiClient.get('/me', bearerToken: token), _profileOf);
  }

  @override
  Future<PlatformAdminResult<PlatformAdminProfile>> profile() =>
      _authenticated<PlatformAdminProfile>((String token) => apiClient.get('/me', bearerToken: token), _profileOf);

  @override
  Future<void> signOut() async {
    final String? token = _token;
    await _forget();
    if (token != null) await apiClient.post('/auth/logout', bearerToken: token);
  }

  @override
  Future<PlatformAdminResult<PlatformMarketDirectory>> markets() => _authenticated<PlatformMarketDirectory>(
        (String token) => apiClient.get('/markets', bearerToken: token),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformMarketDirectory.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformOverviewModel>> overview({required String market, String? from}) =>
      _authenticated<PlatformOverviewModel>(
        (String token) => apiClient.get(
          '/overview',
          bearerToken: token,
          query: <String, String>{'market': market, if (from != null) 'from': from},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformOverviewModel.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformHealthModel>> health({required String market, String? from}) =>
      _authenticated<PlatformHealthModel>(
        (String token) => apiClient.get(
          '/health',
          bearerToken: token,
          query: <String, String>{'market': market, if (from != null) 'from': from},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformHealthModel.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformReportState>> reports({required String market, String? from}) =>
      _authenticated<PlatformReportState>(
        (String token) => apiClient.get(
          '/reports',
          bearerToken: token,
          // The market and the first day, as the overview and the health of a
          // market are asked for: the LAST day is the server's, because the day
          // a report ends on is the day in the zone the platform stamps its rows
          // in, and this phone's is not always that zone.
          query: <String, String>{'market': market, if (from != null) 'from': from},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformReportState.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformAlertPage>> alerts({
    required String market,
    required int page,
    required int perPage,
    String? severity,
  }) =>
      _authenticated<PlatformAlertPage>(
        (String token) => apiClient.get(
          '/alerts',
          bearerToken: token,
          query: <String, String>{
            'market': market,
            'page': '$page',
            'per_page': '$perPage',
            if (severity != null) 'severity': severity,
          },
        ),
        (PlatformAdminReply reply) =>
            reply.data is List ? PlatformAlertPage.fromJson(PlatformJson.maps(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformAlertEntities>> alertEntities({required String alertId}) =>
      _authenticated<PlatformAlertEntities>(
        (String token) => apiClient.get('/alerts/$alertId', bearerToken: token),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformAlertEntities.fromJson(PlatformJson.map(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformAlertAcknowledged>> acknowledgeAlert({
    required String alertId,
    String? note,
  }) =>
      _authenticated<PlatformAlertAcknowledged>(
        (String token) => apiClient.post(
          '/alerts/$alertId/acknowledgement',
          bearerToken: token,
          // No market: the alert's market is the alert's own. A client that could
          // name one could name another's (L2-3). The note is left out entirely
          // when there is none, rather than sent as an empty string.
          body: <String, Object?>{if (note != null && note.isNotEmpty) 'note': note},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformAlertAcknowledged.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformMarketNotePage>> marketNotes({
    required String market,
    required int page,
    required int perPage,
  }) =>
      _authenticated<PlatformMarketNotePage>(
        (String token) => apiClient.get(
          '/market-notes',
          bearerToken: token,
          query: <String, String>{'market': market, 'page': '$page', 'per_page': '$perPage'},
        ),
        (PlatformAdminReply reply) =>
            reply.data is List ? PlatformMarketNotePage.fromJson(PlatformJson.maps(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformMarketNoteModel>> writeMarketNote({
    required String market,
    required String note,
  }) =>
      _authenticated<PlatformMarketNoteModel>(
        (String token) => apiClient.post(
          '/market-notes',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{'note': note},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformMarketNoteModel.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformMarketSettingsPage>> marketSettings({required String market}) =>
      _authenticated<PlatformMarketSettingsPage>(
        (String token) => apiClient.get('/market-settings', bearerToken: token, query: <String, String>{'market': market}),
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformMarketSettingsPage.fromJson(PlatformJson.maps(reply.data), reply.meta)
            : null,
      );

  @override
  Future<PlatformAdminResult<PlatformMarketSettingChanged>> writeMarketSetting({
    required String market,
    required String setting,
    required String? value,
  }) =>
      _authenticated<PlatformMarketSettingChanged>(
        (String token) => apiClient.post(
          '/market-settings',
          bearerToken: token,
          query: <String, String>{'market': market},
          // `value` is sent even when it is null: null is how a setting is CLEARED,
          // which is a decision and not an omission (L2-5).
          body: <String, Object?>{'setting': setting, 'value': value},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformMarketSettingChanged.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformSellerTaskApprovalPage>> sellerTaskApprovals({
    required String market,
    required int page,
    required int perPage,
  }) =>
      _authenticated<PlatformSellerTaskApprovalPage>(
        (String token) => apiClient.get(
          '/seller-task-approvals',
          bearerToken: token,
          query: <String, String>{'market': market, 'page': '$page', 'per_page': '$perPage'},
        ),
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformSellerTaskApprovalPage.fromJson(PlatformJson.maps(reply.data), reply.meta)
            : null,
      );

  @override
  Future<PlatformAdminResult<PlatformSellerTaskDecided>> decideSellerTask({
    required String market,
    required int sellerId,
    required String task,
    required String decision,
    String? note,
  }) =>
      _authenticated<PlatformSellerTaskDecided>(
        (String token) => apiClient.post(
          '/seller-task-approvals',
          bearerToken: token,
          query: <String, String>{'market': market},
          // The market IS sent, because a decision is OF a market and there is no
          // row to take one from. The note is left out when there is none: an
          // absent reason is not an empty one (L2-6).
          body: <String, Object?>{
            'seller_id': sellerId,
            'task': task,
            'decision': decision,
            if (note != null && note.isNotEmpty) 'note': note,
          },
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformSellerTaskDecided.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<List<PlatformSessionModel>>> sessions() => _authenticated<List<PlatformSessionModel>>(
        (String token) => apiClient.get('/sessions', bearerToken: token),
        (PlatformAdminReply reply) =>
            reply.data is List ? PlatformJson.maps(reply.data).map(PlatformSessionModel.fromJson).toList() : null,
      );

  @override
  Future<PlatformAdminResult<int>> endSession(int id) => _authenticated<int>(
        (String token) => apiClient.delete('/sessions/$id', bearerToken: token),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformJson.integer(PlatformJson.map(reply.data)['id']) : null,
      );

  @override
  Future<PlatformAdminResult<int>> endOtherSessions() => _authenticated<int>(
        (String token) => apiClient.delete('/sessions', bearerToken: token),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformJson.integer(PlatformJson.map(reply.data)['ended']) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformDeviceList>> devices() => _authenticated<PlatformDeviceList>(
        (String token) => apiClient.get('/devices', bearerToken: token),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformDeviceList.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformDeviceRegistration>> registerDevice({
    required PlatformDevicePlatform platform,
    required String pushToken,
  }) =>
      _authenticated<PlatformDeviceRegistration>(
        (String token) => apiClient.post(
          '/devices',
          bearerToken: token,
          // The platform and the token, and NO topics: a device cannot ask for
          // one. What it was subscribed to is in the answer.
          body: <String, Object?>{'platform': platform.wire, 'push_token': pushToken},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformDeviceRegistration.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<int>> forgetDevice(int id) => _authenticated<int>(
        (String token) => apiClient.delete('/devices/$id', bearerToken: token),
        // The answer is `removed`, so the id is this call's own and not the
        // server's: there is nothing else for a success to be.
        (PlatformAdminReply reply) => PlatformJson.flag(PlatformJson.map(reply.data)['removed']) ? id : null,
      );

  @override
  Future<PlatformAdminResult<PlatformStockReviewPage>> stockReviews({
    required String market,
    required int page,
    required int perPage,
  }) =>
      _authenticated<PlatformStockReviewPage>(
        (String token) => apiClient.get(
          '/stock-reviews',
          bearerToken: token,
          query: <String, String>{'market': market, 'page': '$page', 'per_page': '$perPage'},
        ),
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformStockReviewPage.fromJson(PlatformJson.maps(reply.data), reply.meta)
            : null,
      );

  @override
  Future<PlatformAdminResult<PlatformStockReviewAsked>> askStockReview({required int productId, String? note}) =>
      _authenticated<PlatformStockReviewAsked>(
        (String token) => apiClient.post(
          '/stock-reviews',
          bearerToken: token,
          // The note is left out when there is none, and never sent empty: the
          // server reads an empty value as a field that was sent, and refuses it.
          body: <String, Object?>{'product_id': productId, if (note != null && note.isNotEmpty) 'note': note},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformStockReviewAsked.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformSupportIssuePage>> supportIssues({
    required String market,
    required int page,
    required int perPage,
  }) =>
      _authenticated<PlatformSupportIssuePage>(
        (String token) => apiClient.get(
          '/support-issues',
          bearerToken: token,
          query: <String, String>{'market': market, 'page': '$page', 'per_page': '$perPage'},
        ),
        // The rows are in `data` and the envelope -- the market, the moment and the
        // paging -- is in `meta`, which is the shape every list of this API has.
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformSupportIssuePage.fromJson(PlatformJson.maps(reply.data), reply.meta)
            : null,
      );

  @override
  Future<PlatformAdminResult<PlatformSupportAssignment>> assignSupportIssue({
    required int issueId,
    required int assigneeId,
  }) =>
      _authenticated<PlatformSupportAssignment>(
        (String token) => apiClient.post(
          '/support-issues/$issueId/assignee',
          bearerToken: token,
          body: <String, Object?>{'assignee_id': assigneeId},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformSupportAssignment.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformAuditPage>> auditLogs({required int page, required int perPage}) =>
      _authenticated<PlatformAuditPage>(
        (String token) => apiClient.get(
          '/audit-logs',
          bearerToken: token,
          query: <String, String>{'page': '$page', 'per_page': '$perPage'},
        ),
        (PlatformAdminReply reply) =>
            reply.data is List ? PlatformAuditPage.fromJson(PlatformJson.maps(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformOrderPage>> orders({
    required String market,
    required int page,
    required int perPage,
    String? from,
    int? legalEntity,
    PlatformListNarrowing? narrowing,
  }) =>
      _authenticated<PlatformOrderPage>(
        (String token) => apiClient.get(
          '/orders',
          bearerToken: token,
          query: <String, String>{
            'market': market,
            'page': '$page',
            'per_page': '$perPage',
            if (from != null) 'from': from,
            // Left out when no company was asked for, and never sent empty: the
            // server reads an empty value as none asked for, so sending one
            // would work and would say the opposite of what the call means.
            if (legalEntity != null) 'legal_entity': '$legalEntity',
            ..._narrowed(narrowing),
          },
        ),
        // The envelope of this answer is in `data`, not in `meta`: the market it is
        // of, the window it covers and the moment it was worked out are beside the
        // rows, and `meta` holds the paging alone.
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformOrderPage.fromJson(PlatformJson.map(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformReturnPage>> returns({
    required String market,
    required int page,
    required int perPage,
    String? from,
    PlatformListNarrowing? narrowing,
  }) =>
      _authenticated<PlatformReturnPage>(
        (String token) => apiClient.get(
          '/returns',
          bearerToken: token,
          query: <String, String>{
            'market': market,
            'page': '$page',
            'per_page': '$perPage',
            if (from != null) 'from': from,
            ..._narrowed(narrowing),
          },
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformReturnPage.fromJson(PlatformJson.map(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformProductPage>> products({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  }) =>
      _authenticated<PlatformProductPage>(
        (String token) => apiClient.get(
          '/products',
          bearerToken: token,
          // No `from`: this answer has no window to ask for.
          query: <String, String>{
            'market': market,
            'page': '$page',
            'per_page': '$perPage',
            ..._narrowed(narrowing),
          },
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformProductPage.fromJson(PlatformJson.map(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformInventoryPage>> inventory({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  }) =>
      _authenticated<PlatformInventoryPage>(
        (String token) => apiClient.get(
          '/inventory',
          bearerToken: token,
          // No `from`, for the reason `/products` sends none.
          query: <String, String>{
            'market': market,
            'page': '$page',
            'per_page': '$perPage',
            ..._narrowed(narrowing),
          },
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformInventoryPage.fromJson(PlatformJson.map(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformSellerPage>> sellers({
    required String market,
    required int page,
    required int perPage,
    PlatformListNarrowing? narrowing,
  }) =>
      _authenticated<PlatformSellerPage>(
        (String token) => apiClient.get(
          '/sellers',
          bearerToken: token,
          // No `from`, for the reason `/products` sends none.
          query: <String, String>{
            'market': market,
            'page': '$page',
            'per_page': '$perPage',
            ..._narrowed(narrowing),
          },
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformSellerPage.fromJson(PlatformJson.map(reply.data), reply.meta) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformLogisticsState>> logistics({required String market}) =>
      _authenticated<PlatformLogisticsState>(
        (String token) => apiClient.get(
          '/logistics',
          bearerToken: token,
          // The market alone: no page, no window. Whether a market can deliver
          // is a state, and the server takes neither.
          query: <String, String>{'market': market},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformLogisticsState.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformConfigurationState>> configuration({required String market}) =>
      _authenticated<PlatformConfigurationState>(
        (String token) => apiClient.get(
          '/configuration',
          bearerToken: token,
          // The market alone, for the reason `/logistics` sends nothing else:
          // how a market is set up is a state.
          query: <String, String>{'market': market},
        ),
        (PlatformAdminReply reply) =>
            reply.data is Map ? PlatformConfigurationState.fromJson(PlatformJson.map(reply.data)) : null,
      );

  @override
  Future<PlatformAdminResult<PlatformExportFile>> exportOrders({
    required String market,
    required String from,
    required String to,
  }) =>
      _authenticatedFile<PlatformExportFile>(
        (String token) => apiClient.getFile(
          '/exports/orders',
          bearerToken: token,
          // BOTH ends of the window, where every other windowed call sends only
          // the first: a file names the window it covers in its own watermark,
          // and a server-chosen last day would put a day in that line that the
          // operator never asked for.
          query: <String, String>{'market': market, 'from': from, 'to': to},
        ),
        (PlatformAdminFileReply reply) => PlatformExportFile(name: reply.name, text: reply.text),
      );

  /// What a list is asked beside its market and its page, when an alert led to it. Nothing is sent for a member that
  /// says nothing.
  Map<String, String> _narrowed(PlatformListNarrowing? narrowing) => <String, String>{
        if (narrowing?.condition != null) 'condition': narrowing!.condition!,
        if (narrowing?.id != null) 'id': '${narrowing!.id}',
      };

  PlatformAdminProfile? _profileOf(PlatformAdminReply reply) =>
      reply.data is Map ? PlatformAdminProfile.fromJson(PlatformJson.map(reply.data)) : null;

  @override
  Future<PlatformAdminResult<T>> asTheOperator<T>(
    Future<PlatformAdminResult<PlatformAdminReply>> Function(String token) call,
    T? Function(PlatformAdminReply reply) parse,
  ) =>
      _authenticated<T>(call, parse);

  /// [endsSessionOnRefusal] is false for the one call whose 401 is NOT about the
  /// token: see [stepUp].
  Future<PlatformAdminResult<T>> _authenticated<T>(
    Future<PlatformAdminResult<PlatformAdminReply>> Function(String token) call,
    T? Function(PlatformAdminReply reply) parse, {
    bool endsSessionOnRefusal = true,
  }) async {
    final String? token = _token;
    if (token == null) return PlatformAdminResult<T>.failure(const PlatformAdminFailure.unauthenticated());

    final PlatformAdminResult<PlatformAdminReply> result = await call(token);
    if (endsSessionOnRefusal) await _dropSessionIfRefused(result.failure, token);
    return _shaped(result, parse);
  }

  /// The same, for the one call of this API that answers a FILE. Dart infers no
  /// part of a type argument list, so a second entry point costs less than making
  /// every call site of the first name the shape of its own answer. What happens
  /// to the session is in one place all the same.
  Future<PlatformAdminResult<T>> _authenticatedFile<T>(
    Future<PlatformAdminResult<PlatformAdminFileReply>> Function(String token) call,
    T? Function(PlatformAdminFileReply reply) parse,
  ) async {
    final String? token = _token;
    if (token == null) return PlatformAdminResult<T>.failure(const PlatformAdminFailure.unauthenticated());

    final PlatformAdminResult<PlatformAdminFileReply> result = await call(token);
    await _dropSessionIfRefused(result.failure, token);

    final PlatformAdminFileReply? reply = result.value;
    if (reply == null) return PlatformAdminResult<T>.failure(result.failure!);

    final T? value = parse(reply);
    return value == null
        ? PlatformAdminResult<T>.failure(const PlatformAdminFailure.malformed())
        : PlatformAdminResult<T>.success(value);
  }

  /// Only the session that asked is dropped: an answer that arrives after the
  /// admin has signed out and in again must not end the new one.
  Future<void> _dropSessionIfRefused(PlatformAdminFailure? failure, String token) async {
    if (failure?.kind == PlatformAdminFailureKind.unauthenticated && token == _token) await _forget();
  }

  PlatformAdminResult<T> _shaped<T>(
      PlatformAdminResult<PlatformAdminReply> result, T? Function(PlatformAdminReply reply) parse) {
    final PlatformAdminReply? reply = result.value;
    if (reply == null) return PlatformAdminResult<T>.failure(result.failure!);

    final T? value = parse(reply);
    return value == null
        ? PlatformAdminResult<T>.failure(const PlatformAdminFailure.malformed())
        : PlatformAdminResult<T>.success(value);
  }

  /// Keeps the session an answer opened, here and in the secure storage. An answer with no token is one that
  /// cannot be used, and keeps nothing.
  Future<PlatformAdminFailure?> _open(PlatformAdminSignIn signIn) async {
    if (signIn.token.isEmpty) return const PlatformAdminFailure.malformed();

    _token = signIn.token;
    await tokenStore.write(StoredPlatformSession(token: signIn.token, expiresAt: signIn.expiresAt));
    return null;
  }

  Future<void> _forget() {
    _token = null;
    return tokenStore.clear();
  }
}
