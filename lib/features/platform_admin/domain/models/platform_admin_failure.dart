import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// Every way a call to the platform admin API can come to nothing.
enum PlatformAdminFailureKind {
  /// Any failure to authenticate, which the API answers with one 401 and no hint. At the second step of the sign-in it
  /// is also what a wrong code, a used code and a challenge that is over answer.
  unauthenticated,

  /// 403: the market is not in the viewer's grant.
  marketNotAllowed,

  /// 403: the part of the API the call belongs to is not in the viewer's grant. The token is good.
  capabilityNotAllowed,

  /// 403 from the export: the token is good and so is the grant, and what is
  /// missing is the second factor proved again within the last few minutes.
  /// `POST /auth/step-up` answers it without signing in again, so this is the
  /// one refusal the app can clear from the screen it happened on.
  stepUpRequired,

  /// 403: the token is good, the grant is good and the part of the API is in it,
  /// and the grant is not of the CLASS the act belongs to (GCC-20 level 2).
  ///
  /// A capability is not a level, and this is the refusal that says so: an
  /// operator who monitors holds the key to a part and may not act in it. There
  /// is nothing the app can do about it -- no code, no retry, no other screen --
  /// and a grant is changed by the platform's operator and never from a phone.
  levelNotAllowed,

  /// 404 from the sessions route: not one of the viewer's own open sessions.
  sessionNotFound,

  /// 404 from the devices route: not a phone THIS session registered. A device
  /// belongs to the session, so another session's is not found either, and so is
  /// one the session has already forgotten.
  deviceNotFound,

  /// 404 from the alerts: what the alert counted is over, or it is of a market
  /// the viewer may not see. The API does not say which, and nor does this.
  alertNotFound,

  /// 404 for a row that is not there, or is not of the market asked about. The API does not say which.
  notFound,

  /// 403: the token and the grant are good, and the admin's own role in the panel does not hold this part of it in this
  /// market. What the phone may do is the narrower of the two.
  panelPermissionMissing,

  /// 409: what the panel itself would refuse now. [PlatformAdminFailure.reason] says which rule, where it is one the API names.
  notPossible,

  /// 409: somebody else changed the draft of a theme after this phone read it. Nothing was written, and it has to be read again.
  themeDraftChanged,

  /// 409: what this phone was looking at -- a price, a stock, an offer, a coupon, a set of products, a published version --
  /// changed before the act arrived. Nothing was written, and it has to be read again and decided again.
  changedMeanwhile,

  /// 422 from a form: [PlatformAdminFailure.fields] names the fields the server did not take.
  invalidFields,

  /// Any other 404: the API is switched off, or the router has no such route.
  notAvailable,

  /// 422: the API could not read what it was asked.
  invalidRequest,

  /// 409 from the export: this installation's orders do not record which market
  /// they were sold in, so there is nothing to export BY market. The API is
  /// serving and the request was well formed: this one answer cannot be given,
  /// and no retry changes that.
  orderMarketNotRecorded,

  /// 409 from the orders list: this installation's orders do not record which
  /// COMPANY sold them, so a list cannot be divided by one. A different fact
  /// from [orderMarketNotRecorded] and a different migration: a platform can
  /// record the market of an order and not its selling company, and the list is
  /// served either way -- it is the narrowing alone that cannot be given.
  orderLegalEntityNotRecorded,

  /// 426: this build speaks an older contract level than the oldest the server
  /// answers, so it would not understand what it was given. It is the one
  /// refusal the sign-in itself can return, and there is nothing to retry: the
  /// app has to be updated.
  appTooOld,

  /// 429: too many attempts or requests.
  throttled,

  /// 503: the API is on but its tables are not there yet.
  notReady,

  /// Any other status.
  server,

  /// No answer: no connection, a timeout, a certificate refused.
  network,

  /// An answer that is not what the contract says.
  malformed,
}

/// What went wrong, and nothing the server said about it.
///
/// A message, a body or a header could carry a secret into a log or a report, and
/// the app localises by [code] and [kind] anyway, so neither is kept.
class PlatformAdminFailure {
  final PlatformAdminFailureKind kind;
  final int? statusCode;

  /// The `code` of the first error of the body, when it has one.
  final String? code;

  /// When the API says to try again, for a throttled call.
  final DateTime? retryAt;

  /// The part of the API a grant lacks, for a call it refused for that. Null when the API does not name one this app knows.
  final PlatformCapability? capability;

  /// The word of the API for the rule that stood in the way, for a [PlatformAdminFailureKind.notPossible]. A sentence is not kept.
  final String? reason;

  /// The names of the fields a form was refused for, and nothing of what the server said about them.
  final List<String> fields;

  const PlatformAdminFailure._(this.kind,
      {this.statusCode, this.code, this.retryAt, this.capability, this.reason, this.fields = const <String>[]});

  const PlatformAdminFailure.network() : this._(PlatformAdminFailureKind.network);

  /// The session is over without the API having been asked: its token has run out.
  const PlatformAdminFailure.unauthenticated() : this._(PlatformAdminFailureKind.unauthenticated);

  const PlatformAdminFailure.malformed() : this._(PlatformAdminFailureKind.malformed);

  /// The longest wait a `Retry-After` is allowed to name, so that the moment it
  /// names can always be written down.
  static const Duration _longestWait = Duration(days: 1);

  factory PlatformAdminFailure.fromResponse({
    required int statusCode,
    Object? body,
    String? retryAfter,
    DateTime? now,
  }) {
    final String? code = _firstErrorCode(body);

    return switch (statusCode) {
      401 => PlatformAdminFailure._(PlatformAdminFailureKind.unauthenticated, statusCode: statusCode, code: code),
      403 => switch (code) {
          'market_not_allowed' =>
            PlatformAdminFailure._(PlatformAdminFailureKind.marketNotAllowed, statusCode: statusCode, code: code),
          'capability_not_allowed' => PlatformAdminFailure._(PlatformAdminFailureKind.capabilityNotAllowed,
              statusCode: statusCode, code: code, capability: _firstErrorCapability(body)),
          'step_up_required' =>
            PlatformAdminFailure._(PlatformAdminFailureKind.stepUpRequired, statusCode: statusCode, code: code),
          'level_not_allowed' =>
            PlatformAdminFailure._(PlatformAdminFailureKind.levelNotAllowed, statusCode: statusCode, code: code),
          'panel_permission_missing' =>
            PlatformAdminFailure._(PlatformAdminFailureKind.panelPermissionMissing, statusCode: statusCode, code: code),
          _ => PlatformAdminFailure._(PlatformAdminFailureKind.server, statusCode: statusCode, code: code),
        },
      404 => PlatformAdminFailure._(
          switch (code) {
            'session_not_found' => PlatformAdminFailureKind.sessionNotFound,
            'device_not_found' => PlatformAdminFailureKind.deviceNotFound,
            'alert_not_found' => PlatformAdminFailureKind.alertNotFound,
            final String row when row.endsWith('_not_found') => PlatformAdminFailureKind.notFound,
            // The API is switched off, or the router has no such route.
            _ => PlatformAdminFailureKind.notAvailable,
          },
          statusCode: statusCode,
          code: code,
        ),
      409 => PlatformAdminFailure._(
          // Only the 409s the contract names, each as its own. Another would be
          // a conflict this app has not been taught, and reading it as one of
          // these would put a sentence about markets, or about companies, in
          // front of something else entirely.
          switch (code) {
            'order_market_not_recorded' => PlatformAdminFailureKind.orderMarketNotRecorded,
            'order_legal_entity_not_recorded' => PlatformAdminFailureKind.orderLegalEntityNotRecorded,
            'not_possible' => PlatformAdminFailureKind.notPossible,
            'theme_draft_changed' => PlatformAdminFailureKind.themeDraftChanged,
            'product_price_changed' ||
            'product_stock_changed' ||
            'offer_changed' ||
            'coupon_changed' ||
            'product_set_changed' ||
            'theme_version_changed' ||
            'support_issue_changed' ||
            'theme_draft_in_use_changed' =>
              PlatformAdminFailureKind.changedMeanwhile,
            _ => PlatformAdminFailureKind.server,
          },
          statusCode: statusCode,
          code: code,
          reason: _firstErrorReason(body),
        ),
      422 => PlatformAdminFailure._(
          code == 'invalid_body' ? PlatformAdminFailureKind.invalidFields : PlatformAdminFailureKind.invalidRequest,
          statusCode: statusCode,
          code: code,
          fields: PlatformJson.map(_firstError(body)['fields']).keys.toList(),
        ),
      426 => PlatformAdminFailure._(PlatformAdminFailureKind.appTooOld, statusCode: statusCode, code: code),
      429 => PlatformAdminFailure._(
          PlatformAdminFailureKind.throttled,
          statusCode: statusCode,
          code: code,
          retryAt: _retryAt(retryAfter, now ?? DateTime.now()),
        ),
      503 => PlatformAdminFailure._(PlatformAdminFailureKind.notReady, statusCode: statusCode, code: code),
      _ => PlatformAdminFailure._(PlatformAdminFailureKind.server, statusCode: statusCode, code: code),
    };
  }

  static Map<String, dynamic> _firstError(Object? body) =>
      PlatformJson.map(PlatformJson.list(PlatformJson.map(body)['errors']).firstOrNull);

  static String? _firstErrorCode(Object? body) => PlatformJson.string(_firstError(body)['code']);

  static PlatformCapability? _firstErrorCapability(Object? body) =>
      PlatformCapability.parse(_firstError(body)['capability']);

  static String? _firstErrorReason(Object? body) {
    final String? reason = PlatformJson.string(_firstError(body)['reason']);
    return reason != null && RegExp(r'^[a-z_]+$').hasMatch(reason) ? reason : null;
  }

  /// `Retry-After` as a number of seconds. A date, a fraction, zero or text is no
  /// time at all: a wrong time is worse than none.
  static DateTime? _retryAt(String? header, DateTime now) {
    final int? seconds = int.tryParse(header?.trim() ?? '');
    if (seconds == null || seconds <= 0) return null;

    final Duration wait = Duration(seconds: seconds);
    return now.add(wait > _longestWait ? _longestWait : wait);
  }

  @override
  String toString() =>
      'PlatformAdminFailure(${kind.name}, status: $statusCode, code: $code${capability == null ? '' : ', capability: ${capability!.name}'})';
}

/// The value of a call, or the reason there is none.
class PlatformAdminResult<T> {
  final T? value;
  final PlatformAdminFailure? failure;

  const PlatformAdminResult.success(T this.value) : failure = null;

  const PlatformAdminResult.failure(PlatformAdminFailure this.failure) : value = null;

  bool get isSuccess => failure == null;
}
