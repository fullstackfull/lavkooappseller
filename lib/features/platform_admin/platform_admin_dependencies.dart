import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_commerce_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_management_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_session_holder.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_theme_repository.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_token_store.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_management_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_service_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_theme_service.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_config.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:url_launcher/url_launcher.dart';

/// Registers what the platform admin shell is made of, and nothing at all while
/// the build has the shell switched off, so that an ordinary build has no
/// platform admin object, request or stored value to speak of.
///
/// The repository is one for the app, because it holds the session; the
/// controller is made for each time the shell is opened.
///
/// [readPushToken] is how the shell is told this phone's push token, for
/// registering it with the alerts. It is a parameter and not a call made here
/// because no file of this feature may name the push service -- the rule that
/// keeps the shell from subscribing a phone to topics of its own choosing -- so
/// the app hands the reading in from outside. A caller that hands none leaves
/// the shell with no way to register a phone, which is said on the screen rather
/// than guessed at.
void registerPlatformAdminDependencies(
  GetIt locator, {
  bool enabled = PlatformAdminConfig.enabled,
  Future<String?> Function()? readPushToken,
  Future<PlatformPickedPicture?> Function() choosePicture = _pictureOfThePhone,
  Future<bool> Function(Uri address) openInBrowser = _browserOfThePhone,
}) {
  if (!enabled) return;

  locator.registerLazySingleton<PlatformAdminTokenStore>(() => SecurePlatformAdminTokenStore());
  locator.registerLazySingleton<PlatformAdminApiClient>(
    () => PlatformAdminApiClient(
      baseUrl: AppConstants.baseUrl,
      languageCode: () => locator<SharedPreferences>().getString(AppConstants.languageCode) ?? 'en',
    ),
  );
  locator.registerLazySingleton<PlatformAdminRepository>(
    () => PlatformAdminRepository(apiClient: locator(), tokenStore: locator()),
  );
  locator.registerLazySingleton<PlatformAdminRepositoryInterface>(() => locator<PlatformAdminRepository>());
  locator.registerLazySingleton<PlatformAdminSessionHolder>(() => locator<PlatformAdminRepository>());
  locator.registerLazySingleton<PlatformAdminPartServices>(
    () => PlatformAdminPartServices(
      management: PlatformAdminManagementService(
        repository: PlatformAdminManagementRepository(apiClient: locator(), session: locator()),
        choosePicture: choosePicture,
      ),
      themes: PlatformAdminThemeService(
        repository: PlatformAdminThemeRepository(apiClient: locator(), session: locator()),
        choosePicture: choosePicture,
        openInBrowser: openInBrowser,
      ),
      commerce: PlatformAdminCommerceService(
        repository: PlatformAdminCommerceRepository(apiClient: locator(), session: locator()),
        choosePicture: choosePicture,
      ),
    ),
  );
  locator.registerLazySingleton<PlatformAdminServiceInterface>(
    () => PlatformAdminService(platformAdminRepoInterface: locator()),
  );
  locator.registerFactory<PlatformAdminController>(
      () => PlatformAdminController(
            platformAdminServiceInterface: locator(),
            partServices: locator<PlatformAdminPartServices>(),
            readPushToken: readPushToken,
          ));
}

/// The largest side a picture of the shop is asked for in.
const double _largestSide = 2400;

Future<PlatformPickedPicture?> _pictureOfThePhone() async {
  final XFile? picked = await ImagePicker()
      .pickImage(source: ImageSource.gallery, maxWidth: _largestSide, maxHeight: _largestSide, imageQuality: 88);

  return picked == null ? null : PlatformPickedPicture(name: picked.name, bytes: await picked.readAsBytes());
}

Future<bool> _browserOfThePhone(Uri address) => launchUrl(address, mode: LaunchMode.externalApplication);
