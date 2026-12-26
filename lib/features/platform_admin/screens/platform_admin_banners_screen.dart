import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_promotions_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The banners of one market: showing and hiding one, writing its words, changing its pictures, and a new one that begins hidden.
class PlatformAdminBannersScreen extends StatefulWidget {
  final PlatformAdminBannersController part;

  const PlatformAdminBannersScreen({super.key, required this.part});

  @override
  State<PlatformAdminBannersScreen> createState() =>
      _PlatformAdminBannersScreenState();
}

class _PlatformAdminBannersScreenState
    extends State<PlatformAdminBannersScreen> {
  PlatformBannerModel? _opened;
  bool _isAboutPictures = false;
  bool _isAdding = false;

  PlatformAdminBannersController get _part => widget.part;

  void _open(PlatformBannerModel banner, {bool isAboutPictures = false}) {
    _part.forgetRefusal();
    setState(() {
      _opened = banner;
      _isAboutPictures = isAboutPictures;
    });
  }

  void _backToTheList() {
    _part.forgetRefusal();
    setState(() {
      _opened = null;
      _isAdding = false;
    });
  }

  Future<void> _showOrHide(PlatformBannerModel banner) => carryOutPlatformAct(
        context,
        part: _part,
        title: getTranslated(
            banner.isShown
                ? 'platform_admin_hide_banner'
                : 'platform_admin_show_banner',
            context)!,
        question:
            '${getTranslated(banner.isShown ? 'platform_admin_hide_banner_question' : 'platform_admin_show_banner_question', context)!}\n${PlatformAdminTexts.marketName(context, _part.session.market)}',
        act: () => _part.showOrHide(banner.id, isShown: !banner.isShown),
        done: getTranslated('platform_admin_saved', context)!,
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          if (_opened case final PlatformBannerModel banner
              when !_part.needsOneMarket) {
            return _isAboutPictures
                ? _BannerPicturesPage(
                    part: _part, banner: banner, onBack: _backToTheList)
                : _BannerWordsPage(
                    part: _part, banner: banner, onBack: _backToTheList);
          }
          if (_isAdding && !_part.needsOneMarket) {
            return _NewBannerPage(part: _part, onBack: _backToTheList);
          }

          return PlatformManagedListView<PlatformBannerModel>(
            part: _part,
            held: _part.banners,
            onLoad: _part.load,
            onLoadMore: _part.loadMore,
            chooseOneMarket:
                getTranslated('platform_admin_banners_one_market', context)!,
            nothingHere: getTranslated('platform_admin_no_banners', context)!,
            above: <Widget>[
              if (_part.may(PlatformCapability.bannerDrafts) &&
                  _part.places.isNotEmpty) ...<Widget>[
                FilledButton.icon(
                  onPressed: () {
                    _part.forgetRefusal();
                    setState(() => _isAdding = true);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                      getTranslated('platform_admin_new_banner', context)!),
                ),
                const SizedBox(height: 12),
              ],
            ],
            tileOf: (PlatformBannerModel banner) => _BannerTile(
              banner: banner,
              isBusy: _part.isWriting,
              onWrite:
                  banner.mayChange && _part.may(PlatformCapability.bannerWords)
                      ? () => _open(banner)
                      : null,
              onChangePicture: banner.mayChange &&
                      _part.may(PlatformCapability.bannerPictures)
                  ? () => _open(banner, isAboutPictures: true)
                  : null,
              onShowOrHide: banner.mayChange &&
                      _part.may(PlatformCapability.bannerVisibility)
                  ? () => _showOrHide(banner)
                  : null,
            ),
          );
        },
      );
}

class _BannerTile extends StatelessWidget {
  final PlatformBannerModel banner;
  final bool isBusy;
  final VoidCallback? onWrite;
  final VoidCallback? onChangePicture;
  final VoidCallback? onShowOrHide;

  const _BannerTile(
      {required this.banner,
      required this.isBusy,
      this.onWrite,
      this.onChangePicture,
      this.onShowOrHide});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String place = PlatformAdminTexts.bannerPlace(context, banner.place);

    return PlatformAdminPanel(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PlatformPicture(
                address: banner.picture, size: 120, width: double.infinity),
            const SizedBox(height: 12),
            Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(banner.title ?? place,
                      style: robotoBold.copyWith(
                          fontSize: 15, color: palette.text)),
                  PlatformAdminTag(
                    label:
                        PlatformAdminTexts.shownOrHidden(context, banner.state),
                    color: banner.isShown ? palette.success : palette.mutedText,
                  ),
                ]),
            if (banner.title != null)
              Text(place,
                  style: robotoRegular.copyWith(
                      fontSize: 13.5, height: 1.6, color: palette.mutedText)),
            if (banner.subTitle != null)
              Text(banner.subTitle!,
                  style: robotoRegular.copyWith(
                      fontSize: 13.5, height: 1.6, color: palette.mutedText)),
            if (!banner.mayChange)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                    getTranslated('platform_admin_banner_elsewhere', context)!,
                    style: robotoRegular.copyWith(
                        fontSize: 13, height: 1.5, color: palette.warning)),
              ),
            if (onWrite != null ||
                onChangePicture != null ||
                onShowOrHide != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                  if (onWrite != null)
                    TextButton(
                      style: platformActionStyle(context),
                      onPressed: isBusy ? null : onWrite,
                      child: Text(
                          getTranslated('platform_admin_edit_words', context)!),
                    ),
                  if (onChangePicture != null)
                    TextButton(
                      style: platformActionStyle(context),
                      onPressed: isBusy ? null : onChangePicture,
                      child: Text(getTranslated(
                          'platform_admin_change_picture', context)!),
                    ),
                  if (onShowOrHide != null)
                    TextButton(
                      style: platformActionStyle(context),
                      onPressed: isBusy ? null : onShowOrHide,
                      child: Text(getTranslated(
                          banner.isShown
                              ? 'platform_admin_hide_banner'
                              : 'platform_admin_show_banner',
                          context)!),
                    ),
                ]),
              ),
          ]),
    );
  }
}

/// The three words a banner has, as fields.
class _BannerWords {
  final TextEditingController title;
  final TextEditingController subTitle;
  final TextEditingController buttonText;

  _BannerWords({String? title, String? subTitle, String? buttonText})
      : title = TextEditingController(text: title),
        subTitle = TextEditingController(text: subTitle),
        buttonText = TextEditingController(text: buttonText);

  void dispose() {
    title.dispose();
    subTitle.dispose();
    buttonText.dispose();
  }

  List<Widget> fields(BuildContext context,
          {required List<String> refused, required VoidCallback onChanged}) =>
      <Widget>[
        PlatformTextField(
          name: getTranslated('platform_admin_banner_title', context)!,
          controller: title,
          error: PlatformAdminTexts.fieldError(context, refused, 'title'),
          onChanged: (_) => onChanged(),
        ),
        PlatformTextField(
          name: getTranslated('platform_admin_banner_sub_title', context)!,
          controller: subTitle,
          error: PlatformAdminTexts.fieldError(context, refused, 'sub_title'),
          onChanged: (_) => onChanged(),
        ),
        PlatformTextField(
          name: getTranslated('platform_admin_banner_button', context)!,
          controller: buttonText,
          error: PlatformAdminTexts.fieldError(context, refused, 'button_text'),
          onChanged: (_) => onChanged(),
        ),
      ];
}

class _BannerWordsPage extends StatefulWidget {
  final PlatformAdminBannersController part;
  final PlatformBannerModel banner;
  final VoidCallback onBack;

  const _BannerWordsPage(
      {required this.part, required this.banner, required this.onBack});

  @override
  State<_BannerWordsPage> createState() => _BannerWordsPageState();
}

class _BannerWordsPageState extends State<_BannerWordsPage> {
  late final _BannerWords _words = _BannerWords(
    title: widget.banner.title,
    subTitle: widget.banner.subTitle,
    buttonText: widget.banner.buttonText,
  );

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  bool get _isChanged =>
      _words.title.text != (widget.banner.title ?? '') ||
      _words.subTitle.text != (widget.banner.subTitle ?? '') ||
      _words.buttonText.text != (widget.banner.buttonText ?? '');

  Future<void> _save() async {
    final bool isDone = await carryOutPlatformAct(
      context,
      part: widget.part,
      title: getTranslated('platform_admin_save_words', context)!,
      question:
          '${getTranslated(widget.banner.isShown ? 'platform_admin_save_shown_banner_question' : 'platform_admin_save_hidden_banner_question', context)!}\n${PlatformAdminTexts.marketName(context, widget.part.session.market)}',
      act: () => widget.part.writeWords(
        widget.banner.id,
        title: _words.title.text,
        subTitle: _words.subTitle.text,
        buttonText: _words.buttonText.text,
      ),
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (isDone) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final PlatformAdminFailure? refusal = widget.part.refusal;

    return PlatformInsidePage(
      title: getTranslated('platform_admin_edit_words', context)!,
      note: PlatformAdminTexts.bannerPlace(context, widget.banner.place),
      onBack: widget.onBack,
      hasUnsaved: _isChanged,
      foot: PlatformFormFoot(
        text: getTranslated('platform_admin_save_words', context)!,
        isBusy: widget.part.isWriting,
        onPressed: _isChanged ? _save : null,
      ),
      children: <Widget>[
        if (refusal != null) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 14)
        ],
        PlatformPicture(
            address: widget.banner.picture, size: 140, width: double.infinity),
        const SizedBox(height: 16),
        ..._words.fields(context,
            refused: refusal?.fields ?? const <String>[],
            onChanged: () => setState(() {})),
      ],
    );
  }
}

/// Another picture for a banner: the one of wide screens, the one of phones, or both.
class _BannerPicturesPage extends StatefulWidget {
  final PlatformAdminBannersController part;
  final PlatformBannerModel banner;
  final VoidCallback onBack;

  const _BannerPicturesPage(
      {required this.part, required this.banner, required this.onBack});

  @override
  State<_BannerPicturesPage> createState() => _BannerPicturesPageState();
}

class _BannerPicturesPageState extends State<_BannerPicturesPage> {
  PlatformPickedPicture? _picture;
  PlatformPickedPicture? _mobilePicture;

  bool get _isChanged => _picture != null || _mobilePicture != null;

  Future<void> _pick(void Function(PlatformPickedPicture picture) keep) async {
    final PlatformPickedPicture? picture =
        await widget.part.service.pickPicture();
    if (picture != null && mounted) setState(() => keep(picture));
  }

  Future<void> _save() async {
    final bool isDone = await carryOutPlatformAct(
      context,
      part: widget.part,
      title: getTranslated('platform_admin_change_picture', context)!,
      question:
          '${getTranslated(widget.banner.isShown ? 'platform_admin_picture_of_shown_banner_question' : 'platform_admin_picture_of_hidden_banner_question', context)!}\n${PlatformAdminTexts.marketName(context, widget.part.session.market)}',
      act: () => widget.part.replacePictures(widget.banner.id,
          picture: _picture, mobilePicture: _mobilePicture),
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (isDone) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final PlatformAdminFailure? refusal = widget.part.refusal;
    final List<String> refused = refusal?.fields ?? const <String>[];
    final PlatformBannerModel banner = widget.banner;
    final String place = PlatformAdminTexts.bannerPlace(context, banner.place);

    return PlatformInsidePage(
      title: getTranslated('platform_admin_change_picture', context)!,
      note: banner.title == null ? place : '${banner.title} \u00b7 $place',
      onBack: widget.onBack,
      hasUnsaved: _isChanged,
      foot: PlatformFormFoot(
        text: getTranslated('platform_admin_save_picture', context)!,
        isBusy: widget.part.isWriting,
        onPressed: _isChanged ? _save : null,
      ),
      children: <Widget>[
        if (refusal != null) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 14)
        ],
        PlatformPictureField(
          name: getTranslated('platform_admin_banner_picture', context)!,
          address: banner.picture,
          picked: _picture,
          fits: widget.part.fits(banner.place, field: 'picture'),
          error: PlatformAdminTexts.fieldError(context, refused, 'picture'),
          onPick: () =>
              _pick((PlatformPickedPicture picture) => _picture = picture),
          onRemove:
              _picture == null ? null : () => setState(() => _picture = null),
        ),
        PlatformPictureField(
          name: getTranslated('platform_admin_banner_mobile_picture', context)!,
          address: banner.mobilePicture,
          note: banner.mobilePicture == null
              ? getTranslated('platform_admin_phones_see_the_other', context)
              : null,
          picked: _mobilePicture,
          fits: widget.part.fits(banner.place, field: 'mobile_picture'),
          error:
              PlatformAdminTexts.fieldError(context, refused, 'mobile_picture'),
          onPick: () => _pick(
              (PlatformPickedPicture picture) => _mobilePicture = picture),
          onRemove: _mobilePicture == null
              ? null
              : () => setState(() => _mobilePicture = null),
        ),
      ],
    );
  }
}

class _NewBannerPage extends StatefulWidget {
  final PlatformAdminBannersController part;
  final VoidCallback onBack;

  const _NewBannerPage({required this.part, required this.onBack});

  @override
  State<_NewBannerPage> createState() => _NewBannerPageState();
}

class _NewBannerPageState extends State<_NewBannerPage> {
  final _BannerWords _words = _BannerWords();
  final TextEditingController _link = TextEditingController();
  String? _place;
  PlatformPickedPicture? _picture;
  PlatformPickedPicture? _mobilePicture;

  @override
  void dispose() {
    _words.dispose();
    _link.dispose();
    super.dispose();
  }

  bool get _isStarted =>
      _place != null ||
      _picture != null ||
      _mobilePicture != null ||
      _link.text.isNotEmpty;

  bool get _isComplete =>
      _place != null && _picture != null && _link.text.trim().isNotEmpty;

  Future<void> _save() async {
    final PlatformNewBanner banner = PlatformNewBanner(
      place: _place!,
      url: _link.text,
      title: _words.title.text,
      subTitle: _words.subTitle.text,
      buttonText: _words.buttonText.text,
      picture: _picture!,
      mobilePicture: _mobilePicture,
    );
    final bool isDone = await carryOutPlatformAct(
      context,
      part: widget.part,
      title: getTranslated('platform_admin_new_banner', context)!,
      question:
          '${getTranslated('platform_admin_new_banner_question', context)!}\n${PlatformAdminTexts.marketName(context, widget.part.session.market)}',
      act: () => widget.part.draft(banner),
      done: getTranslated('platform_admin_draft_saved', context)!,
    );
    if (isDone) widget.onBack();
  }

  Future<void> _pick(void Function(PlatformPickedPicture picture) keep) async {
    final PlatformPickedPicture? picture =
        await widget.part.service.pickPicture();
    if (picture != null && mounted) setState(() => keep(picture));
  }

  @override
  Widget build(BuildContext context) {
    final PlatformAdminFailure? refusal = widget.part.refusal;
    final List<String> refused = refusal?.fields ?? const <String>[];

    return PlatformInsidePage(
      title: getTranslated('platform_admin_new_banner', context)!,
      note: PlatformAdminTexts.marketName(context, widget.part.session.market),
      onBack: widget.onBack,
      hasUnsaved: _isStarted,
      foot: PlatformFormFoot(
        text: getTranslated('platform_admin_save_draft', context)!,
        isBusy: widget.part.isWriting,
        onPressed: _isComplete ? _save : null,
      ),
      children: <Widget>[
        PlatformAdminNote(
            text: getTranslated('platform_admin_new_banner_note', context)!),
        const SizedBox(height: 14),
        if (refusal != null) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 14)
        ],
        LavkooSelectWidget<String>(
          label: getTranslated('platform_admin_banner_place', context)!,
          isRequired: true,
          options: <String, String>{
            for (final String place in widget.part.places)
              place: PlatformAdminTexts.bannerPlace(context, place),
          },
          chosen: _place,
          onChosen: (String place) => setState(() => _place = place),
        ),
        const SizedBox(height: 16),
        PlatformPictureField(
          name: getTranslated('platform_admin_banner_picture', context)!,
          isRequired: true,
          picked: _picture,
          fits: widget.part.fits(_place, field: 'picture'),
          error: PlatformAdminTexts.fieldError(context, refused, 'picture'),
          onPick: () =>
              _pick((PlatformPickedPicture picture) => _picture = picture),
          onRemove: () => setState(() => _picture = null),
        ),
        PlatformPictureField(
          name: getTranslated('platform_admin_banner_mobile_picture', context)!,
          note: getTranslated('optional', context),
          picked: _mobilePicture,
          fits: widget.part.fits(_place, field: 'mobile_picture'),
          error:
              PlatformAdminTexts.fieldError(context, refused, 'mobile_picture'),
          onPick: () => _pick(
              (PlatformPickedPicture picture) => _mobilePicture = picture),
          onRemove: () => setState(() => _mobilePicture = null),
        ),
        PlatformTextField(
          name: getTranslated('platform_admin_banner_link', context)!,
          note: getTranslated('platform_admin_banner_link_note', context),
          controller: _link,
          isRequired: true,
          keyboard: TextInputType.url,
          direction: TextDirection.ltr,
          error: PlatformAdminTexts.fieldError(context, refused, 'url'),
          onChanged: (_) => setState(() {}),
        ),
        ..._words.fields(context,
            refused: refused, onChanged: () => setState(() {})),
      ],
    );
  }
}
