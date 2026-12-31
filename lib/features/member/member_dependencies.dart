import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_api_client.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_token_store.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// The session is one for the app; the controller is made each time a member comes in, so that nothing of one stays for the next.
void registerMemberDependencies(GetIt locator) {
  locator.registerLazySingleton<MemberSession>(() => MemberSession(
        client: MemberApiClient(
          baseUrl: AppConstants.baseUrl,
          languageCode: () =>
              locator<SharedPreferences>()
                  .getString(AppConstants.languageCode) ??
              AppConstants.languages.first.languageCode ??
              'en',
        ),
        store: SecureMemberTokenStore(),
      ));
}
