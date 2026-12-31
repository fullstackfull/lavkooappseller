import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';

/// The answer to the sign-in form that says: this is no seller but a member, who looks after a page of the shop.
abstract final class MemberSignIn {
  /// Their token, or nothing where the answer is one for a seller, a refusal, or that of a server that knows no members.
  static String? tokenIn(ApiResponse answer) {
    final Object? said = answer.response?.data;
    if (answer.response?.statusCode != 200 || said is! Map) return null;
    final Object? token =
        said['signed_in_as'] == 'member' ? said['token'] : null;

    return token is String && token.isNotEmpty ? token : null;
  }
}
