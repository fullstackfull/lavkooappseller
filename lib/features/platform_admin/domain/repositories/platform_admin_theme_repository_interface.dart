import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';

/// The themes of the markets (F-037): reading them, and changing a DRAFT of one. There is no way here to publish.
///
/// Every change of a draft carries the stamp the draft was read with, and answers the one it has afterwards.
abstract interface class PlatformAdminThemeRepositoryInterface {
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

  Future<PlatformAdminResult<PlatformThemePreview>> preview(
      {required String market, int? version});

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
    required String direction,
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
    required String state,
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

  Future<PlatformAdminResult<PlatformThemePublication>> publication(
      {required String market});

  /// Gives the draft as it stands a name of its own; work goes on in a copy of it.
  Future<PlatformAdminResult<PlatformThemeStamp>> keepVersion(
      {required String market,
      required int draftId,
      required String stamp,
      required String name});

  Future<PlatformAdminResult<PlatformThemePublication>> publish(
      {required String market, required Map<String, Object?> body});

  /// Makes a draft out of an earlier version. [draftId] is the draft that was seen, or null where there was none.
  Future<PlatformAdminResult<PlatformThemeStamp>> restore(
      {required String market, required int versionId, int? draftId});
}
