import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/domain/services/security_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';

/// The shop's security desk and its integrations.
///
/// One controller for both because they answer the same question from two
/// sides — who can act as this shop — and because a seller looking at "who has
/// a way in" wants their people and their keys on one screen rather than two.
class SecurityController with ChangeNotifier {
  final SecurityServiceInterface securityServiceInterface;
  SecurityController({required this.securityServiceInterface});

  Map<String, List<String>> _permissionGroups = <String, List<String>>{};
  Map<String, List<String>> get permissionGroups => _permissionGroups;

  List<SellerRoleModel> _roles = <SellerRoleModel>[];
  List<SellerRoleModel> get roles => _roles;

  List<SellerStaffModel> _staff = <SellerStaffModel>[];
  List<SellerStaffModel> get staff => _staff;

  List<AccessHolderModel> _access = <AccessHolderModel>[];
  List<AccessHolderModel> get access => _access;

  List<AuditEntryModel> _audit = <AuditEntryModel>[];
  List<AuditEntryModel> get audit => _audit;

  List<ApiKeyModel> _keys = <ApiKeyModel>[];
  List<ApiKeyModel> get keys => _keys;

  List<String> _grantableScopes = <String>[];
  List<String> get grantableScopes => _grantableScopes;

  List<String> _events = <String>[];
  List<String> get events => _events;

  List<WebhookModel> _webhooks = <WebhookModel>[];
  List<WebhookModel> get webhooks => _webhooks;

  List<WebhookDeliveryModel> _deliveries = <WebhookDeliveryModel>[];
  List<WebhookDeliveryModel> get deliveries => _deliveries;

  String? _auditFilter;
  String? get auditFilter => _auditFilter;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// What was sent to the address one looks at, while it is not known nothing.
  List<WebhookDeliveryModel>? _deliveriesOf;
  List<WebhookDeliveryModel>? get deliveriesOf => _deliveriesOf;

  /// Whether the record is on its way for another filter.
  bool _isReadingLog = false;
  bool get isReadingLog => _isReadingLog;

  /// The plaintext of a key that was just issued.
  ///
  /// Held only until the seller dismisses it. There is no endpoint that returns
  /// it again, so the screen has to make that plain rather than letting them
  /// close the sheet and come back for it.
  String? _freshKey;
  String? get freshKey => _freshKey;

  /// Same for a webhook's signing secret.
  String? _freshSecret;
  String? get freshSecret => _freshSecret;

  /// Why a part of the page could not be read, by its name: a refusal is not an empty list, and says so in its place.
  final Map<String, String> _refusals = <String, String>{};
  String? refusalOf(String part) => _refusals[part];

  void readsAgain(String part) => _refusals.remove(part);

  Future<void> load() async {
    _isLoading = true;
    _refusals.clear();
    notifyListeners();

    await Future.wait([
      _loadPermissions(),
      _loadRoles(),
      _loadStaff(),
      _loadAccess(),
      _loadAudit(),
      _loadKeys(),
      _loadEvents(),
      _loadWebhooks(),
      _loadDeliveries(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  void clearFreshCredentials() {
    _freshKey = null;
    _freshSecret = null;
    notifyListeners();
  }

  Future<void> filterAudit(String? action) async {
    _auditFilter = action;
    _refusals.remove('log');
    _isReadingLog = true;
    notifyListeners();
    await _loadAudit();
    _isReadingLog = false;
    notifyListeners();
  }

  Future<String?> saveRole({int? id, required String name, required List<String> permissions}) =>
      _write(() => securityServiceInterface.saveRole({'name': name, 'permissions': permissions}, id: id));

  Future<String?> deleteRole(int id) => _write(() => securityServiceInterface.deleteRole(id));

  Future<String?> saveStaff({
    int? id,
    required String name,
    String? email,
    String? password,
    int? roleId,
    String status = 'active',
  }) {
    final Map<String, dynamic> payload = {'name': name, 'seller_role_id': roleId, 'status': status};

    if (email != null && email.isNotEmpty) payload['email'] = email;
    if (password != null && password.isNotEmpty) payload['password'] = password;

    return _write(() => securityServiceInterface.saveStaff(payload, id: id));
  }

  Future<String?> signOutStaff(int id) => _write(() => securityServiceInterface.signOutStaff(id));

  Future<String?> deleteStaff(int id) => _write(() => securityServiceInterface.deleteStaff(id));

  /// Issue a key and hold on to the plaintext for the one moment it exists.
  Future<String?> issueKey({required String name, required List<String> scopes}) => _write(
        () => securityServiceInterface.issueKey({'name': name, 'scopes': scopes}),
        onTaken: (Map<String, dynamic> answer) => _freshKey = answer['key']?.toString(),
      );

  Future<String?> revokeKey(int id) => _write(() => securityServiceInterface.revokeKey(id));

  Future<String?> saveWebhook({
    int? id,
    required String name,
    required String url,
    required List<String> events,
  }) =>
      _write(
        () => securityServiceInterface.saveWebhook({'name': name, 'url': url, 'events': events}, id: id),
        onTaken: (Map<String, dynamic> answer) {
          if (id == null) _freshSecret = answer['secret']?.toString();
        },
      );

  Future<String?> setWebhookStatus(int id, String status) =>
      _write(() => securityServiceInterface.setWebhookStatus(id, status));

  Future<String?> deleteWebhook(int id) => _write(() => securityServiceInterface.deleteWebhook(id));

  Future<String?> testWebhook(int id, String event) =>
      _write(() => securityServiceInterface.testWebhook(id, event));

  /// What was sent to one address, or to all of them when nothing is named.
  Future<void> showDeliveriesFor(int? webhookId) async {
    _deliveriesOf = null;
    readsAgain('deliveries');
    notifyListeners();
    _deliveriesOf = await _readDeliveries(webhookId: webhookId);
    notifyListeners();
  }

  /// Sends something and reads the page again when it was taken: a role that changes moves people between rows. Answers nothing then, and
  /// otherwise why it was not taken.
  Future<String?> _write(Future<dynamic> Function() call, {void Function(Map<String, dynamic> answer)? onTaken}) async {
    final ApiResponse answer = await call() as ApiResponse;
    final String? refusal = ApiChecker.refusalIn(answer);
    if (refusal != null) return refusal;

    final dynamic said = answer.response?.data;
    if (said is Map) onTaken?.call(Map<String, dynamic>.from(said));
    await load();

    return null;
  }

  Future<void> _loadPermissions() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getPermissions(), of: 'roles');
    final dynamic groups = data?['groups'];

    if (groups is Map) {
      _permissionGroups = groups.map(
        (key, value) => MapEntry(key.toString(), value is List ? value.map((e) => e.toString()).toList() : <String>[]),
      );
    }
  }

  Future<void> _loadRoles() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getRoles(), of: 'roles');
    _roles = _list(data?['roles'], SellerRoleModel.fromJson);
  }

  Future<void> _loadStaff() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getStaff(), of: 'people');
    _staff = _list(data?['staff'], SellerStaffModel.fromJson);
  }

  Future<void> _loadAccess() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getAccess(), of: 'people');
    _access = _list(data?['holders'], AccessHolderModel.fromJson);
  }

  Future<void> _loadAudit() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getAudit(action: _auditFilter), of: 'log');
    _audit = _list(data?['entries'], AuditEntryModel.fromJson);
  }

  Future<void> _loadKeys() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getKeys(), of: 'keys');
    _keys = _list(data?['keys'], ApiKeyModel.fromJson);
    _grantableScopes = data?['grantable_scopes'] is List
        ? (data!['grantable_scopes'] as List).map((e) => e.toString()).toList()
        : <String>[];
  }

  Future<void> _loadEvents() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getEvents());
    _events = data?['events'] is List ? (data!['events'] as List).map((e) => e.toString()).toList() : <String>[];
  }

  Future<void> _loadWebhooks() async {
    final Map<String, dynamic>? data = await _read(securityServiceInterface.getWebhooks(), of: 'keys');
    _webhooks = _list(data?['webhooks'], WebhookModel.fromJson);
  }

  Future<void> _loadDeliveries() async {
    _deliveries = await _readDeliveries() ?? const <WebhookDeliveryModel>[];
  }

  Future<List<WebhookDeliveryModel>?> _readDeliveries({int? webhookId}) async {
    final Map<String, dynamic>? data =
        await _read(securityServiceInterface.getDeliveries(webhookId: webhookId), of: 'deliveries');

    return data == null ? null : _list(data['deliveries'], WebhookDeliveryModel.fromJson);
  }

  Future<Map<String, dynamic>?> _read(Future<dynamic> response, {String? of}) async {
    final dynamic result = await response;

    if (result is ApiResponse && result.response?.statusCode == 200 && result.response?.data is Map) {
      return Map<String, dynamic>.from(result.response!.data);
    }

    if (result is ApiResponse) {
      final BuildContext? context = Get.context;
      if (of == null || context == null || !context.mounted || result.error == 'unauthorized') {
        ApiChecker.checkApi(result);
      } else {
        _refusals[of] = ApiChecker.wordsOf(result, context) ?? '';
      }
    }

    return null;
  }

  List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) build) => raw is List
      ? raw.whereType<Map>().map((e) => build(Map<String, dynamic>.from(e))).toList()
      : <T>[];
}
