import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_switch_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The offers of one market (F-048): their days, their picture, the products in them, and whether customers see them.
/// A new one begins switched off and without products. An offer changes no price.
class PlatformAdminOffersScreen extends StatefulWidget {
  final PlatformAdminOffersController part;

  const PlatformAdminOffersScreen({super.key, required this.part});

  @override
  State<PlatformAdminOffersScreen> createState() =>
      _PlatformAdminOffersScreenState();
}

enum _View { list, offer, form }

class _PlatformAdminOffersScreenState extends State<PlatformAdminOffersScreen> {
  _View _view = _View.list;
  int? _opened;

  PlatformAdminOffersController get _part => widget.part;

  void _go(_View view) {
    _part.forgetRefusal();
    setState(() => _view = view);
  }

  void _open(int offerId) {
    _part.open(offerId, force: true);
    _opened = offerId;
    _go(_View.offer);
  }

  void _backToTheList() {
    _opened = null;
    _go(_View.list);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          final int? opened = _opened;
          if (_part.needsOneMarket || _view == _View.list) {
            return _list(context);
          }
          if (_view == _View.form) {
            return _OfferForm(
                part: _part,
                seen: opened == null ? null : _part.offer.value,
                onBack:
                    opened == null ? _backToTheList : () => _go(_View.offer));
          }

          return _OfferPage(
              part: _part,
              offerId: opened!,
              onBack: _backToTheList,
              onEdit: () => _go(_View.form));
        },
      );

  Widget _list(BuildContext context) => PlatformManagedListView<PlatformOffer>(
        part: _part,
        held: _part.offers,
        onLoad: _part.load,
        onLoadMore: _part.loadMore,
        chooseOneMarket:
            getTranslated('platform_admin_offers_one_market', context)!,
        nothingHere: getTranslated('platform_admin_no_offers', context)!,
        above: <Widget>[
          PlatformAdminNote(
              text: getTranslated('platform_admin_offers_note', context)!),
          const SizedBox(height: 12),
          if (_part.may(PlatformCapability.offerDrafts) &&
              _part.offers.value != null) ...<Widget>[
            FilledButton.icon(
              onPressed: () {
                _opened = null;
                _go(_View.form);
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(getTranslated('platform_admin_new_offer', context)!),
            ),
            const SizedBox(height: 12),
          ],
        ],
        tileOf: (PlatformOffer offer) => PlatformRowWidget(
          icon: Icons.bolt_outlined,
          title: offer.title,
          tags: <Widget>[PlatformOnOffTag(row: offer)],
          facts: <String>[
            PlatformAdminTexts.offerKind(context, offer.kind),
            PlatformAdminTexts.days(context, offer.startDate, offer.endDate),
            '${getTranslated('products', context)}: ${offer.productsCount}',
          ],
          below: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: platformActionStyle(context),
                onPressed: () => _open(offer.id),
                child:
                    Text(getTranslated('platform_admin_open_offer', context)!),
              ),
            ),
          ],
        ),
      );
}

class _OfferPage extends StatefulWidget {
  final PlatformAdminOffersController part;
  final int offerId;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  const _OfferPage(
      {required this.part,
      required this.offerId,
      required this.onBack,
      required this.onEdit});

  @override
  State<_OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends State<_OfferPage> {
  final TextEditingController _search = TextEditingController();

  PlatformAdminOffersController get _part => widget.part;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addOrRemove(PlatformOffer offer, PlatformOfferProduct product,
          {required bool isAdded}) =>
      carryOutPlatformAct(
        context,
        part: _part,
        title: getTranslated(
            isAdded
                ? 'platform_admin_put_in_offer'
                : 'platform_admin_take_out_of_offer',
            context)!,
        question: '${product.name}\n${offer.title}',
        act: () => _part.addOrRemove(offer.id, product.id, isAdded: isAdded),
        done: getTranslated('platform_admin_saved', context)!,
      );

  @override
  Widget build(BuildContext context) {
    final PlatformOffer? offer = _part.offer.value;

    return PlatformInsidePage(
      title: offer?.title ?? getTranslated('platform_admin_offers', context)!,
      note: PlatformAdminTexts.marketName(context, _part.session.market),
      onBack: widget.onBack,
      onRefresh: () => _part.open(widget.offerId, force: true),
      children: <Widget>[
        PlatformRefusalView(
            part: _part, onReadAgain: () => _part.readAgain(widget.offerId)),
        PlatformHeldView<PlatformOffer>(
          held: _part.offer,
          onRetry: () => _part.open(widget.offerId, force: true),
          builder: (BuildContext context, PlatformOffer offer) => <Widget>[
            _about(context, offer),
            const SizedBox(height: 12),
            _products(context, offer),
          ],
        ),
      ],
    );
  }

  Widget _about(BuildContext context, PlatformOffer offer) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminPanel(
      child: PlatformAdminPanelHeading(
        title: PlatformAdminTexts.offerKind(context, offer.kind),
        beside: PlatformOnOffTag(row: offer),
        children: <Widget>[
          const SizedBox(height: 4),
          Text(PlatformAdminTexts.days(context, offer.startDate, offer.endDate),
              style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
          if (offer.picture != null) ...<Widget>[
            const SizedBox(height: 10),
            PlatformPicture(address: offer.picture, size: 96),
          ],
          if (!offer.mayChange)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  PlatformAdminTexts.notPossible(
                      context, 'offer_also_runs_in_another_market'),
                  style: robotoRegular.copyWith(
                      fontSize: 13.5, height: 1.5, color: palette.mutedText)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                if (_part.may(PlatformCapability.offerSwitch))
                  PlatformSwitchButton(
                    part: _part,
                    row: offer,
                    questionOn: getTranslated(
                        'platform_admin_offer_on_question', context)!,
                    questionOff: getTranslated(
                        'platform_admin_offer_off_question', context)!,
                    onSwitch: () => _part.switchIt(offer),
                  ),
                if (_part.may(PlatformCapability.offerChanges))
                  TextButton.icon(
                    style: platformActionStyle(context),
                    onPressed: _part.isWriting ? null : widget.onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(getTranslated('edit', context)!),
                  ),
              ]),
            ),
          if (_part.stoodDown > 0) ...<Widget>[
            const SizedBox(height: 10),
            PlatformAdminNote(
                text:
                    getTranslated('platform_admin_offer_stood_down', context)!),
          ],
        ],
      ),
    );
  }

  Widget _products(BuildContext context, PlatformOffer offer) {
    final bool mayArrange =
        offer.mayChange && _part.may(PlatformCapability.offerProducts);

    return PlatformAdminPanel(
      child: PlatformAdminPanelHeading(
        title:
            '${getTranslated('products', context)!} (${offer.products.length})',
        children: <Widget>[
          const SizedBox(height: 8),
          if (offer.products.isEmpty)
            Text(getTranslated('platform_admin_offer_empty', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5,
                    color: LavkooPalette.of(context).mutedText)),
          for (final PlatformOfferProduct product in offer.products)
            _OfferProductRow(
              product: product,
              icon: Icons.remove_circle_outline_rounded,
              tooltip:
                  getTranslated('platform_admin_take_out_of_offer', context)!,
              onPressed: mayArrange && !_part.isWriting
                  ? () => _addOrRemove(offer, product, isAdded: false)
                  : null,
            ),
          if (mayArrange) ...<Widget>[
            const SizedBox(height: 10),
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (String typed) => _part.find(offer.id, typed),
              decoration: InputDecoration(
                hintText: getTranslated('platform_admin_find_product', context),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 8),
            if (_part.search.isNotEmpty && offer.found.isEmpty)
              Text(getTranslated('nothing_found', context)!,
                  style: robotoRegular.copyWith(
                      fontSize: 13.5,
                      color: LavkooPalette.of(context).mutedText)),
            for (final PlatformOfferProduct product in offer.found)
              _OfferProductRow(
                product: product,
                icon: Icons.add_circle_outline_rounded,
                tooltip: getTranslated('platform_admin_put_in_offer', context)!,
                onPressed: _part.isWriting
                    ? null
                    : () => _addOrRemove(offer, product, isAdded: true),
              ),
          ],
        ],
      ),
    );
  }
}

class _OfferProductRow extends StatelessWidget {
  final PlatformOfferProduct product;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _OfferProductRow(
      {required this.product,
      required this.icon,
      required this.tooltip,
      required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: <Widget>[
        PlatformPicture(address: product.picture, size: 44),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(product.name,
                    style: robotoMedium.copyWith(
                        fontSize: 14, color: palette.text)),
                Text(
                    getTranslated(
                        product.isOwn
                            ? 'platform_admin_of_the_platform'
                            : 'platform_admin_of_a_shop',
                        context)!,
                    style: robotoRegular.copyWith(
                        fontSize: 12.5, color: palette.mutedText)),
              ]),
        ),
        if (onPressed != null)
          IconButton(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon, color: palette.primary)),
      ]),
    );
  }
}

/// A new offer, or the names, the days and the picture of the one that is open.
class _OfferForm extends StatefulWidget {
  final PlatformAdminOffersController part;
  final PlatformOffer? seen;
  final VoidCallback onBack;

  const _OfferForm(
      {required this.part, required this.seen, required this.onBack});

  @override
  State<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<_OfferForm> {
  static const String _neededLocale = 'en';
  static const int _longestName = 150;
  static const Duration _week = Duration(days: 7);

  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late final PlatformOffer? _seen = widget.seen;
  late final Map<String, TextEditingController> _names =
      <String, TextEditingController>{
    for (final String locale in _part.locales)
      locale: TextEditingController(text: _seen?.words[locale]),
  };
  late String _kind = _seen?.kind ?? _part.kinds.firstOrNull ?? '';
  late DateTime _from = DateTime.tryParse(_seen?.startDate ?? '') ?? _today;
  late DateTime _until =
      DateTime.tryParse(_seen?.endDate ?? '') ?? _today.add(_week);
  PlatformPickedPicture? _picture;

  PlatformAdminOffersController get _part => widget.part;

  @override
  void dispose() {
    for (final TextEditingController name in _names.values) {
      name.dispose();
    }
    super.dispose();
  }

  bool get _needsPicture => _seen == null && _kind == PlatformOffer.flash;

  bool get _isChanged => _picture != null || _changes().isNotEmpty;

  bool get _isComplete =>
      (_names[_neededLocale]?.text.trim().isNotEmpty ?? false) &&
      (!_needsPicture || _picture != null);

  static String _day(DateTime day) => day.toIso8601String().split('T').first;

  List<PlatformChange> _changes() => PlatformChange.among(<PlatformChange>[
        for (final MapEntry<String, TextEditingController> name
            in _names.entries)
          PlatformChange(
            name:
                '${getTranslated('name', context)} · ${PlatformLanguages.name(context, name.key)}',
            before: _seen?.words[name.key] ?? '',
            after: name.value.text.trim(),
            isFigure: false,
          ),
        if (_seen case final PlatformOffer seen)
          PlatformChange(
            name: getTranslated('platform_admin_offer_days', context)!,
            before:
                PlatformAdminTexts.days(context, seen.startDate, seen.endDate),
            after: PlatformAdminTexts.days(context, _day(_from), _day(_until)),
            isFigure: false,
          ),
      ]);

  Future<void> _save() async {
    final PlatformOffer? seen = _seen;
    final PlatformOfferForm form = PlatformOfferForm(
      kind: _kind,
      words: <String, String>{
        for (final MapEntry<String, TextEditingController> name
            in _names.entries)
          name.key: name.value.text,
      },
      from: _from,
      until: _until,
      picture: _picture,
    );
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated(
          seen == null
              ? 'platform_admin_new_offer'
              : 'platform_admin_edit_offer',
          context)!,
      question: getTranslated(
          seen == null
              ? 'platform_admin_new_offer_question'
              : 'platform_admin_edit_offer_question',
          context)!,
      changes: seen == null ? const <PlatformChange>[] : _changes(),
      act: () => seen == null ? _part.draft(form) : _part.change(seen, form),
      done: getTranslated(
          seen == null ? 'platform_admin_draft_saved' : 'platform_admin_saved',
          context)!,
    );
    if (isDone) widget.onBack();
  }

  Future<void> _readAgain() async {
    await _part.readAgain(_seen!.id);
    widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> refused = _part.refusal?.fields ?? const <String>[];

    return PlatformInsidePage(
      title: getTranslated(
          _seen == null
              ? 'platform_admin_new_offer'
              : 'platform_admin_edit_offer',
          context)!,
      note: PlatformAdminTexts.marketName(context, _part.session.market),
      onBack: widget.onBack,
      hasUnsaved: _isChanged,
      foot: PlatformFormFoot(
        text: getTranslated(
            _seen == null ? 'platform_admin_save_draft' : 'save', context)!,
        isBusy: _part.isWriting,
        onPressed: _isChanged && _isComplete ? _save : null,
      ),
      children: <Widget>[
        PlatformRefusalView(part: _part, onReadAgain: _readAgain),
        if (_seen == null) ...<Widget>[
          PlatformAdminNote(
              text: getTranslated('platform_admin_new_offer_note', context)!),
          const SizedBox(height: 14),
          PlatformChipRow<String>(
            selected: _kind,
            options: <PlatformChipOption<String>>[
              for (final String kind in _part.kinds)
                PlatformChipOption<String>(
                    value: kind,
                    label: PlatformAdminTexts.offerKind(context, kind)),
            ],
            onSelected: (String kind) => setState(() => _kind = kind),
          ),
          const SizedBox(height: 16),
        ],
        for (final MapEntry<String, TextEditingController> name
            in _names.entries)
          PlatformTextField(
            name:
                '${getTranslated('name', context)!} · ${PlatformLanguages.name(context, name.key)}',
            controller: name.value,
            isRequired: name.key == _neededLocale,
            most: _longestName,
            direction: PlatformLanguages.directionOf(name.key),
            error: PlatformAdminTexts.fieldError(
                context, refused, 'words.${name.key}'),
            onChanged: (_) => setState(() {}),
          ),
        PlatformDayField(
          name: getTranslated('start_date', context)!,
          day: _from,
          first: _from.isBefore(_today) ? _from : _today,
          onChosen: (DateTime day) => setState(() {
            _from = day;
            if (_until.isBefore(day)) _until = day;
          }),
        ),
        PlatformDayField(
          name: getTranslated('end_date', context)!,
          day: _until,
          first: _from,
          onChosen: (DateTime day) => setState(() => _until = day),
        ),
        PlatformPictureField(
          name: getTranslated('image', context)!,
          isRequired: _needsPicture,
          picked: _picture,
          address: _seen?.picture,
          fits: _part.fits,
          error: PlatformAdminTexts.fieldError(context, refused, 'picture'),
          onPick: () async {
            final PlatformPickedPicture? picture =
                await _part.service.pickPicture();
            if (picture != null && mounted) setState(() => _picture = picture);
          },
          onRemove:
              _picture == null ? null : () => setState(() => _picture = null),
        ),
      ],
    );
  }
}
