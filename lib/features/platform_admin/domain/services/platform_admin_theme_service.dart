import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_theme_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_theme_service_interface.dart';

class PlatformAdminThemeService implements PlatformAdminThemeServiceInterface {
  final PlatformAdminThemeRepositoryInterface repository;
  final Future<PlatformPickedPicture?> Function() choosePicture;
  final Future<bool> Function(Uri address) openInBrowser;

  const PlatformAdminThemeService({
    required this.repository,
    required this.choosePicture,
    required this.openInBrowser,
  });

  @override
  Future<PlatformAdminResult<List<PlatformMarketTheme>>> themes() =>
      repository.themes();

  @override
  Future<PlatformAdminResult<List<PlatformThemeVersion>>> versions(
          {required String market}) =>
      repository.versions(market: market);

  @override
  Future<PlatformAdminResult<PlatformThemeDraft>> draft(
          {required String market, required String page}) =>
      repository.draft(market: market, page: page);

  @override
  Future<PlatformAdminResult<PlatformThemeSection>> section(
          {required String market, required int sectionId}) =>
      repository.section(market: market, sectionId: sectionId);

  @override
  Future<PlatformAdminResult<PlatformThemeLook>> look(
          {required String market}) =>
      repository.look(market: market);

  @override
  Future<PlatformAdminResult<PlatformThemePictures>> pictures(
          {required String market, required int page}) =>
      repository.pictures(market: market, page: page);

  @override
  Future<PlatformAdminResult<PlatformThemeStarts>> starts(
          {required String market}) =>
      repository.starts(market: market);

  @override
  Future<PlatformAdminResult<PlatformThemeStarted>> begin(
          {required String market, String? starter, String? fromMarket}) =>
      repository.begin(
          market: market, starter: starter, fromMarket: fromMarket);

  @override
  Future<PlatformAdminResult<List<PlatformThemePart>>> parts(
          {required String market, required String page}) =>
      repository.parts(market: market, page: page);

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> addPart({
    required String market,
    required String stamp,
    required String page,
    required String part,
  }) =>
      repository.addPart(market: market, stamp: stamp, page: page, part: part);

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> startDraft(
          {required String market}) =>
      repository.startDraft(market: market);

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> takeStep({
    required String market,
    required String stamp,
    required PlatformThemeStep step,
  }) =>
      repository.takeStep(market: market, stamp: stamp, direction: step.name);

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> writeOrder({
    required String market,
    required String stamp,
    required String page,
    required List<int> sections,
  }) =>
      repository.writeOrder(
          market: market, stamp: stamp, page: page, sections: sections);

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> writeWords({
    required String market,
    required String stamp,
    required int sectionId,
    required Map<String, Object?> fields,
    int? cardId,
  }) =>
      repository.writeWords(
          market: market,
          stamp: stamp,
          sectionId: sectionId,
          fields: fields,
          cardId: cardId);

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> showOrHide({
    required String market,
    required String stamp,
    required int sectionId,
    required bool isVisible,
    int? cardId,
  }) =>
      repository.showOrHide(
        market: market,
        stamp: stamp,
        sectionId: sectionId,
        state: isVisible ? 'visible' : 'hidden',
        cardId: cardId,
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> writeLook({
    required String market,
    required String stamp,
    required Map<String, Map<String, Object?>> look,
  }) =>
      repository.writeLook(market: market, stamp: stamp, look: look);

  @override
  Future<PlatformAdminResult<PlatformThemePicture>> keepPicture({
    required String market,
    required String label,
    required PlatformPickedPicture picture,
  }) =>
      repository.keepPicture(
          market: market, label: label.trim(), picture: picture);

  @override
  Future<PlatformAdminResult<PlatformThemePublication>> publication(
          {required String market}) =>
      repository.publication(market: market);

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> keepVersion(
          {required String market,
          required PlatformThemePublication seen,
          required String name}) =>
      repository.keepVersion(
          market: market,
          draftId: seen.draft!.id,
          stamp: seen.stamp,
          name: name.trim());

  @override
  Future<PlatformAdminResult<PlatformThemePublication>> publish(
          {required String market,
          required PlatformThemePublication seen,
          required String note,
          String? surface}) =>
      repository.publish(market: market, body: <String, Object?>{
        'draft_id': seen.draft!.id,
        'stamp': seen.stamp,
        'seen': <String, Object?>{
          'web': seen.onWebsite?.id,
          'app': seen.inApps?.id
        },
        if (note.trim().isNotEmpty) 'note': note.trim(),
        if (surface != null) 'surface': surface,
      });

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> restore(
          {required String market, required int versionId, int? draftId}) =>
      repository.restore(
          market: market, versionId: versionId, draftId: draftId);

  @override
  Future<PlatformPickedPicture?> pickPicture() => choosePicture();

  @override
  Future<PlatformAdminResult<bool>> openPreview(
      {required String market, int? version}) async {
    final PlatformAdminResult<PlatformThemePreview> asked =
        await repository.preview(market: market, version: version);
    final PlatformThemePreview? preview = asked.value;

    return preview == null
        ? PlatformAdminResult<bool>.failure(asked.failure!)
        : PlatformAdminResult<bool>.success(
            await openInBrowser(preview.address));
  }
}
