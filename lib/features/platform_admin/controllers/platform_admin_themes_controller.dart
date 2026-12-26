import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_theme_service_interface.dart';

/// The themes of the markets, and the draft of the one that is open (F-037).
///
/// The market here is the one chosen on this part's own list, which the server sends: a theme is worked on for longer
/// than a list is read, and the market of the rest of the shell stays where it was.
///
/// Every change is sent with the stamp the draft had when it was read. A draft somebody else changed meanwhile is
/// refused with nothing written, and is read again before anything else can be changed.
class PlatformAdminThemesController extends PlatformAdminPartController {
  PlatformAdminThemesController(
      {required super.session, required this.service});

  static const String home = 'home';

  final PlatformAdminThemeServiceInterface service;

  final PlatformAdminHeld<List<PlatformMarketTheme>> themes =
      PlatformAdminHeld<List<PlatformMarketTheme>>();
  final PlatformAdminHeld<PlatformThemeDraft> draft =
      PlatformAdminHeld<PlatformThemeDraft>();
  final PlatformAdminHeld<PlatformThemeSection> section =
      PlatformAdminHeld<PlatformThemeSection>();
  final PlatformAdminHeld<PlatformThemeLook> look =
      PlatformAdminHeld<PlatformThemeLook>();
  final PlatformAdminHeld<List<PlatformThemeVersion>> versions =
      PlatformAdminHeld<List<PlatformThemeVersion>>();
  final PlatformAdminHeld<PlatformThemePictures> pictures =
      PlatformAdminHeld<PlatformThemePictures>();

  final PlatformAdminHeld<PlatformThemeStarts> starts =
      PlatformAdminHeld<PlatformThemeStarts>();
  final PlatformAdminHeld<List<PlatformThemePart>> parts =
      PlatformAdminHeld<List<PlatformThemePart>>();

  /// What publishing the draft would change, read when it is about to be decided.
  final PlatformAdminHeld<PlatformThemePublication> publication =
      PlatformAdminHeld<PlatformThemePublication>();

  String? _market;
  bool _isStarting = false;
  PlatformThemeStarted? _started;
  String _page = home;
  int _picturesPage = 1;

  String? get market => _market;
  String get page => _page;

  String get pageTitle =>
      draft.value?.pages
          .where((PlatformThemePage page) => page.slug == _page)
          .firstOrNull
          ?.title ??
      _page;

  /// Whether the market that is open is choosing what its first draft begins with.
  bool get isStarting => _isStarting;

  /// What did not come along with the draft that was just started, until the market is left.
  PlatformThemeStarted? get started => _started;

  PlatformMarketTheme? get theme => themes.value
      ?.where((PlatformMarketTheme theme) => theme.market == _market)
      .firstOrNull;

  /// Whether the market that is open has no draft, which the server says with a 404 of its own.
  bool get hasNoDraft => draft.failure?.code == 'theme_draft_not_found';

  Future<void> load({bool force = false}) =>
      read<List<PlatformMarketTheme>>(themes,
          of: 'themes', force: force, ask: service.themes);

  void openMarket(String market) {
    _market = market;
    _page = home;
    forgetRefusal();
    loadDraft();
  }

  /// Opens a market that has no theme of its own, on what it can start from.
  void openStarts(String market) {
    _market = market;
    _isStarting = true;
    forgetRefusal();
    loadStarts();
  }

  void closeMarket() {
    _leaveMarket();
    forgetRefusal();
    tell();
    load(force: true);
  }

  /// Leaves the form that is open, so that the next one opened is read as it stands then.
  void closeForm() {
    <PlatformAdminHeld<Object?>>[section, look, publication].forEach(drop);
    forgetRefusal();
    tell();
  }

  void openPage(String page) {
    if (_page == page) return;

    _page = page;
    loadDraft();
  }

  Future<void> loadDraft({bool force = false}) =>
      _ofMarket((String market) => read<PlatformThemeDraft>(draft,
          of: '$market/$_page',
          force: force,
          ask: () => service.draft(market: market, page: _page)));

  Future<void> openSection(int sectionId, {bool force = false}) =>
      _ofMarket((String market) => read<PlatformThemeSection>(section,
          of: '$market/$sectionId',
          force: force,
          ask: () => service.section(market: market, sectionId: sectionId)));

  Future<void> loadLook({bool force = false}) =>
      _ofMarket((String market) => read<PlatformThemeLook>(look,
          of: market, force: force, ask: () => service.look(market: market)));

  Future<void> loadVersions({bool force = false}) =>
      _ofMarket((String market) => read<List<PlatformThemeVersion>>(versions,
          of: market,
          force: force,
          ask: () => service.versions(market: market)));

  Future<void> loadPublication({bool force = false}) => _ofMarket(
      (String market) => read<PlatformThemePublication>(publication,
          of: market,
          force: force,
          ask: () => service.publication(market: market)));

  /// Gives the draft as it stands a name of its own, and goes on in a copy of it.
  Future<bool> keepVersion(PlatformThemePublication seen, String name) async {
    final bool isKept = await _change((String market) =>
        service.keepVersion(market: market, seen: seen, name: name));
    if (isKept) await loadPublication(force: true);
    return isKept;
  }

  /// Puts the draft in front of customers. The market has no draft after it, until another one is started.
  Future<bool> publish(PlatformThemePublication seen,
      {required String note, String? surface}) async {
    final String? market = _market;
    if (market == null) return false;

    final PlatformThemePublication? published =
        await write<PlatformThemePublication>(() =>
            service.publish(
                market: market, seen: seen, note: note, surface: surface));
    if (published == null) return false;

    keep<PlatformThemePublication>(publication, published);
    await Future.wait(
        <Future<void>>[load(force: true), loadDraft(force: true)]);
    return true;
  }

  /// Makes an earlier version the draft of the market, instead of the one it has.
  Future<bool> restore(int versionId) async {
    final bool isRestored = await _change((String market) => service.restore(
        market: market, versionId: versionId, draftId: draftSeen));
    if (isRestored) {
      await Future.wait(
          <Future<void>>[load(force: true), loadVersions(force: true)]);
    }
    return isRestored;
  }

  /// The draft the market has, by what was read last of it.
  int? get draftSeen => hasNoDraft ? null : draft.value?.stamp.draftId;

  /// Reads again what customers see and what is about to be, after either changed meanwhile.
  Future<void> readPublicationAgain() async {
    await readDraftAgain();
    await loadPublication(force: true);
  }

  Future<void> loadPictures({bool force = false}) => _ofMarket((String market) {
        _picturesPage = 1;
        return read<PlatformThemePictures>(pictures,
            of: market,
            force: force,
            ask: () => service.pictures(market: market, page: 1));
      });

  Future<void> loadMorePictures() => _ofMarket((String market) async {
        final PlatformThemePictures? soFar = pictures.value;
        if (soFar == null || !soFar.hasMore || pictures.isLoading) return;

        await read<PlatformThemePictures>(pictures, of: market, force: true,
            ask: () async {
          final PlatformAdminResult<PlatformThemePictures> next =
              await service.pictures(market: market, page: _picturesPage + 1);
          final PlatformThemePictures? more = next.value;
          if (more == null) return next;

          _picturesPage++;
          return PlatformAdminResult<PlatformThemePictures>.success(
              PlatformThemePictures(
                  items: <PlatformThemePicture>[...soFar.items, ...more.items],
                  hasMore: more.hasMore));
        });
      });

  Future<void> loadStarts({bool force = false}) =>
      _ofMarket((String market) => read<PlatformThemeStarts>(starts,
          of: market, force: force, ask: () => service.starts(market: market)));

  Future<void> loadParts({bool force = false}) =>
      _ofMarket((String market) => read<List<PlatformThemePart>>(parts,
          of: '$market/$_page',
          force: force,
          ask: () => service.parts(market: market, page: _page)));

  /// Makes the first draft of the market, from a ready-made theme or from the theme of another market, and opens it.
  Future<bool> begin({String? starter, String? fromMarket}) async {
    final String? market = _market;
    if (market == null) return false;

    final PlatformThemeStarted? started = await write<PlatformThemeStarted>(
        () => service.begin(
            market: market, starter: starter, fromMarket: fromMarket));
    if (started == null) return false;

    _isStarting = false;
    _started = started;
    openMarket(market);
    await load(force: true);
    return true;
  }

  /// Puts a ready-made section last on the page that is open. Answers the section, or null where it was refused.
  Future<int?> addPart(String part) async {
    int? added;
    await _change((String market) async {
      final PlatformAdminResult<PlatformThemeStamp> answer =
          await service.addPart(
              market: market,
              stamp: draft.value!.stamp.stamp,
              page: draft.value!.page,
              part: part);
      added = answer.value?.addedSectionId;
      return answer;
    });
    return added;
  }

  Future<bool> startDraft() =>
      _change((String market) => service.startDraft(market: market));

  Future<bool> takeStep(PlatformThemeStep step) =>
      _change((String market) => service.takeStep(
          market: market, stamp: draft.value!.stamp.stamp, step: step));

  Future<bool> writeOrder(List<int> sections) =>
      _change((String market) => service.writeOrder(
          market: market,
          stamp: draft.value!.stamp.stamp,
          page: draft.value!.page,
          sections: sections));

  Future<bool> writeWords(Map<String, Object?> fields, {int? cardId}) =>
      _change((String market) => service.writeWords(
            market: market,
            stamp: section.value!.stamp.stamp,
            sectionId: section.value!.id,
            fields: fields,
            cardId: cardId,
          ));

  Future<bool> showOrHideSection(PlatformThemeSectionRow row) =>
      _change((String market) => service.showOrHide(
            market: market,
            stamp: draft.value!.stamp.stamp,
            sectionId: row.id,
            isVisible: !row.isVisible,
          ));

  Future<bool> showOrHideCard(PlatformThemeCard card) =>
      _change((String market) => service.showOrHide(
            market: market,
            stamp: section.value!.stamp.stamp,
            sectionId: section.value!.id,
            isVisible: !card.isVisible,
            cardId: card.id,
          ));

  Future<bool> writeLook(Map<String, Map<String, Object?>> changes) =>
      _change((String market) => service.writeLook(
          market: market, stamp: look.value!.stamp.stamp, look: changes));

  Future<PlatformThemePicture?> keepPicture(PlatformPickedPicture picture,
      {required String label}) async {
    final String? market = _market;
    if (market == null) return null;

    final PlatformThemePicture? kept = await write<PlatformThemePicture>(() =>
        service.keepPicture(market: market, label: label, picture: picture));
    if (kept != null) await loadPictures(force: true);
    return kept;
  }

  /// Opens the draft, or [version], as a customer would see it. False where nothing could be opened.
  Future<bool> openPreview({int? version}) async {
    final String? market = _market;
    if (market == null) return false;

    return await write<bool>(
            () => service.openPreview(market: market, version: version)) ??
        false;
  }

  /// Reads again whatever of the draft is on the page, after somebody else changed it.
  Future<void> readDraftAgain() async {
    final int? sectionId = section.value?.id;
    forgetRefusal();
    await Future.wait(<Future<void>>[
      loadDraft(force: true),
      if (sectionId != null) openSection(sectionId, force: true),
      if (look.value != null) loadLook(force: true),
    ]);
  }

  Future<bool> _change(
      Future<PlatformAdminResult<PlatformThemeStamp>> Function(String market)
          act) async {
    final String? market = _market;
    if (market == null) return false;

    final PlatformThemeStamp? changed =
        await write<PlatformThemeStamp>(() => act(market));
    if (changed == null) return false;

    await readDraftAgain();
    return true;
  }

  Future<void> _ofMarket(Future<void> Function(String market) work) async {
    final String? market = _market;
    if (market != null) await work(market);
  }

  void _leaveMarket() {
    <PlatformAdminHeld<Object?>>[
      draft,
      section,
      look,
      versions,
      publication,
      pictures,
      starts,
      parts,
    ].forEach(drop);
    _market = null;
    _isStarting = false;
    _started = null;
  }

  @override
  void forget() {
    drop(themes);
    _leaveMarket();
  }
}
