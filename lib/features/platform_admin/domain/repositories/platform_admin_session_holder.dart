import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';

/// The one object that holds the platform session, as another repository of the shell sees it: a way to ask with the
/// session's token, and no way to keep the token or to open a session of its own.
abstract interface class PlatformAdminSessionHolder {
  /// Asks with the token of the session that is open, and drops that session if the server refuses it.
  Future<PlatformAdminResult<T>> asTheOperator<T>(
    Future<PlatformAdminResult<PlatformAdminReply>> Function(String token) call,
    T? Function(PlatformAdminReply reply) parse,
  );
}
