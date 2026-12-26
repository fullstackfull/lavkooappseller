import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_session_holder.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_theme_repository_interface.dart';

/// Asks for the themes of the markets and changes their drafts. It keeps nothing.
class PlatformAdminThemeRepository
    implements PlatformAdminThemeRepositoryInterface {
  final PlatformAdminApiClient apiClient;
  final PlatformAdminSessionHolder session;

  const PlatformAdminThemeRepository(
      {required this.apiClient, required this.session});

  @override
  Future<PlatformAdminResult<List<PlatformMarketTheme>>> themes() =>
      session.asTheOperator<List<PlatformMarketTheme>>(
        (String token) => apiClient.get('/themes', bearerToken: token),
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformJson.maps(reply.data)
                .map(PlatformMarketTheme.fromJson)
                .toList()
            : null,
      );

  @override
  Future<PlatformAdminResult<List<PlatformThemeVersion>>> versions(
          {required String market}) =>
      session.asTheOperator<List<PlatformThemeVersion>>(
        (String token) => apiClient.get(
          '/theme-versions',
          bearerToken: token,
          query: <String, String>{'market': market},
        ),
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformJson.maps(reply.data)
                .map(PlatformThemeVersion.fromJson)
                .toList()
            : null,
      );

  @override
  Future<PlatformAdminResult<PlatformThemeDraft>> draft(
          {required String market, required String page}) =>
      session.asTheOperator<PlatformThemeDraft>(
        (String token) => apiClient.get(
          '/theme-draft',
          bearerToken: token,
          query: <String, String>{'market': market, 'page': page},
        ),
        _row(PlatformThemeDraft.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeSection>> section(
          {required String market, required int sectionId}) =>
      session.asTheOperator<PlatformThemeSection>(
        (String token) => apiClient.get(
          '/theme-sections/$sectionId',
          bearerToken: token,
          query: <String, String>{'market': market},
        ),
        _row(PlatformThemeSection.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeLook>> look(
          {required String market}) =>
      session.asTheOperator<PlatformThemeLook>(
        (String token) => apiClient.get(
          '/theme-look',
          bearerToken: token,
          query: <String, String>{'market': market},
        ),
        _row(PlatformThemeLook.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemePictures>> pictures(
          {required String market, required int page}) =>
      session.asTheOperator<PlatformThemePictures>(
        (String token) => apiClient.get(
          '/theme-pictures',
          bearerToken: token,
          query: <String, String>{'market': market, 'page': '$page'},
        ),
        _row(PlatformThemePictures.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemePreview>> preview(
          {required String market, int? version}) =>
      session.asTheOperator<PlatformThemePreview>(
        (String token) => apiClient.get(
          '/theme-preview',
          bearerToken: token,
          query: <String, String>{
            'market': market,
            if (version != null) 'version': '$version'
          },
        ),
        _row(PlatformThemePreview.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStarts>> starts(
          {required String market}) =>
      session.asTheOperator<PlatformThemeStarts>(
        (String token) => apiClient.get(
          '/theme-starts',
          bearerToken: token,
          query: <String, String>{'market': market},
        ),
        _row(PlatformThemeStarts.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStarted>> begin(
          {required String market, String? starter, String? fromMarket}) =>
      session.asTheOperator<PlatformThemeStarted>(
        (String token) => apiClient.post(
          '/theme-starts',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{
            if (starter != null) 'starter': starter,
            if (fromMarket != null) 'from_market': fromMarket,
          },
        ),
        _row(PlatformThemeStarted.fromJson),
      );

  @override
  Future<PlatformAdminResult<List<PlatformThemePart>>> parts(
          {required String market, required String page}) =>
      session.asTheOperator<List<PlatformThemePart>>(
        (String token) => apiClient.get(
          '/theme-parts',
          bearerToken: token,
          query: <String, String>{'market': market, 'page': page},
        ),
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformJson.maps(reply.data)
                .map(PlatformThemePart.fromJson)
                .toList()
            : null,
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> addPart({
    required String market,
    required String stamp,
    required String page,
    required String part,
  }) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-parts',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{'stamp': stamp, 'page': page, 'part': part},
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> startDraft(
          {required String market}) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-draft',
          bearerToken: token,
          query: <String, String>{'market': market},
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> takeStep({
    required String market,
    required String stamp,
    required String direction,
  }) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-draft/step',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{'stamp': stamp, 'direction': direction},
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> writeOrder({
    required String market,
    required String stamp,
    required String page,
    required List<int> sections,
  }) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-draft/order',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{
            'stamp': stamp,
            'page': page,
            'sections': sections
          },
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> writeWords({
    required String market,
    required String stamp,
    required int sectionId,
    required Map<String, Object?> fields,
    int? cardId,
  }) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-sections/$sectionId/words',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{
            'stamp': stamp,
            'fields': fields,
            if (cardId != null) 'card': cardId
          },
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> showOrHide({
    required String market,
    required String stamp,
    required int sectionId,
    required String state,
    int? cardId,
  }) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-sections/$sectionId/visibility',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{
            'stamp': stamp,
            'state': state,
            if (cardId != null) 'card': cardId
          },
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> writeLook({
    required String market,
    required String stamp,
    required Map<String, Map<String, Object?>> look,
  }) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-look',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{'stamp': stamp, 'look': look},
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemePicture>> keepPicture({
    required String market,
    required String label,
    required PlatformPickedPicture picture,
  }) =>
      session.asTheOperator<PlatformThemePicture>(
        (String token) => apiClient.postForm(
          '/theme-pictures',
          bearerToken: token,
          query: <String, String>{'market': market},
          fields: <String, String?>{'label': label},
          pictures: <String, PlatformPickedPicture?>{'picture': picture},
        ),
        _row(PlatformThemePicture.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemePublication>> publication(
          {required String market}) =>
      session.asTheOperator<PlatformThemePublication>(
        (String token) => apiClient.get('/theme-publication',
            bearerToken: token, query: <String, String>{'market': market}),
        _row(PlatformThemePublication.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> keepVersion(
          {required String market,
          required int draftId,
          required String stamp,
          required String name}) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-versions',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{
            'draft_id': draftId,
            'stamp': stamp,
            'name': name
          },
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemePublication>> publish(
          {required String market, required Map<String, Object?> body}) =>
      session.asTheOperator<PlatformThemePublication>(
        (String token) => apiClient.post('/theme-publication',
            bearerToken: token,
            query: <String, String>{'market': market},
            body: body),
        _row(PlatformThemePublication.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformThemeStamp>> restore(
          {required String market, required int versionId, int? draftId}) =>
      session.asTheOperator<PlatformThemeStamp>(
        (String token) => apiClient.post(
          '/theme-versions/$versionId/restoration',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{'draft_id': draftId},
        ),
        _row(PlatformThemeStamp.fromJson),
      );

  static T? Function(PlatformAdminReply reply) _row<T>(
          T? Function(Map<String, dynamic> json) read) =>
      (PlatformAdminReply reply) =>
          reply.data is Map ? read(PlatformJson.map(reply.data)) : null;
}
