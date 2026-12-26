import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';

enum PlatformThemeStep { undo, redo }

/// The themes of the markets, as the screens ask for them (F-037). A draft is changed and looked at; none is published from here.
abstract interface class PlatformAdminThemeServiceInterface {
  Future<PlatformAdminResult<List<PlatformMarketTheme>>> themes();

  Future<PlatformAdminResult<List<PlatformThemeVersion>>> versions(
      {required String market});

  Future<PlatformAdminResult<PlatformThemeDraft>> draft(
      {required String market, required String page});

  Future<PlatformAdminResult<PlatformThemeSection>> section(
      {required String market, required int sectionId});

  Future<PlatformAdminResult<PlatformThemeLook>> look({required String market});

  Future<PlatformAdminResult<PlatformThemePictures>> pictures(
      {required String market, required int page});

  Future<PlatformAdminResult<PlatformThemeStarts>> starts(
      {required String market});

  Future<PlatformAdminResult<PlatformThemeStarted>> begin(
      {required String market, String? starter, String? fromMarket});

  Future<PlatformAdminResult<List<PlatformThemePart>>> parts(
      {required String market, required String page});

  Future<PlatformAdminResult<PlatformThemeStamp>> addPart({
    required String market,
    required String stamp,
    required String page,
    required String part,
  });

  Future<PlatformAdminResult<PlatformThemeStamp>> startDraft(
      {required String market});

  Future<PlatformAdminResult<PlatformThemeStamp>> takeStep({
    required String market,
    required String stamp,
    required PlatformThemeStep step,
  });

  Future<PlatformAdminResult<PlatformThemeStamp>> writeOrder({
    required String market,
    required String stamp,
    required String page,
    required List<int> sections,
  });

  Future<PlatformAdminResult<PlatformThemeStamp>> writeWords({
    required String market,
    required String stamp,
    required int sectionId,
    required Map<String, Object?> fields,
    int? cardId,
  });

  Future<PlatformAdminResult<PlatformThemeStamp>> showOrHide({
    required String market,
    required String stamp,
    required int sectionId,
    required bool isVisible,
    int? cardId,
  });

  Future<PlatformAdminResult<PlatformThemeStamp>> writeLook({
    required String market,
    required String stamp,
    required Map<String, Map<String, Object?>> look,
  });

  Future<PlatformAdminResult<PlatformThemePicture>> keepPicture({
    required String market,
    required String label,
    required PlatformPickedPicture picture,
  });

  Future<PlatformPickedPicture?> pickPicture();

  /// Asks for a link that shows the draft, or [version], and opens it in the browser of the phone. True once it is open.
  Future<PlatformAdminResult<bool>> openPreview(
      {required String market, int? version});

  Future<PlatformAdminResult<PlatformThemePublication>> publication(
      {required String market});

  Future<PlatformAdminResult<PlatformThemeStamp>> keepVersion(
      {required String market,
      required PlatformThemePublication seen,
      required String name});

  /// Puts the draft that was seen in front of customers: on the website and in the apps, or on one [surface] of the two.
  Future<PlatformAdminResult<PlatformThemePublication>> publish(
      {required String market,
      required PlatformThemePublication seen,
      required String note,
      String? surface});

  Future<PlatformAdminResult<PlatformThemeStamp>> restore(
      {required String market, required int versionId, int? draftId});
}
