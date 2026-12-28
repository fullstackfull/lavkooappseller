import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_promotions_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_page_map.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_season_sheet.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The campaigns of one market that have not been started, and writing a new one down. What a campaign shows, and
/// starting it, are the panel's.
class PlatformAdminCampaignDraftsScreen extends StatefulWidget {
  final PlatformAdminCampaignDraftsController part;

  const PlatformAdminCampaignDraftsScreen({super.key, required this.part});

  @override
  State<PlatformAdminCampaignDraftsScreen> createState() =>
      _PlatformAdminCampaignDraftsScreenState();
}

class _PlatformAdminCampaignDraftsScreenState
    extends State<PlatformAdminCampaignDraftsScreen> {
  bool _isAdding = false;

  PlatformAdminCampaignDraftsController get _part => widget.part;

  void _setAdding(bool isAdding) {
    _part.forgetRefusal();
    setState(() => _isAdding = isAdding);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          if (_isAdding && !_part.needsOneMarket) {
            return _NewCampaignPage(
                part: _part, onBack: () => _setAdding(false));
          }

          return PlatformManagedListView<PlatformCampaignDraft>(
            part: _part,
            held: _part.campaigns,
            onLoad: _part.load,
            onLoadMore: _part.loadMore,
            chooseOneMarket: getTranslated(
                'platform_admin_campaign_drafts_one_market', context)!,
            nothingHere:
                getTranslated('platform_admin_no_campaign_drafts', context)!,
            above: <Widget>[
              PlatformAdminNote(
                  text: getTranslated(
                      'platform_admin_campaign_drafts_note', context)!),
              const SizedBox(height: 16),
            ],
            foot: _part.pages.isEmpty
                ? null
                : PlatformFormFoot(
                    text:
                        getTranslated('platform_admin_new_campaign', context)!,
                    icon: Icons.add_rounded,
                    isBusy: false,
                    onPressed: () => _setAdding(true),
                  ),
            tileOf: (PlatformCampaignDraft campaign) =>
                _CampaignSheet(campaign: campaign),
          );
        },
      );
}

/// A campaign that waits: the page it will dress beside its name, and its days under a ribbon on the calendar.
class _CampaignSheet extends StatelessWidget {
  const _CampaignSheet({required this.campaign});

  final PlatformCampaignDraft campaign;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminPanel(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(children: <Widget>[
              PlatformPageMap(place: campaign.page, width: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(campaign.name,
                          style: LavkooType.words(
                              17, FontWeight.w800, palette.text)),
                      Text(PlatformAdminTexts.shopPage(context, campaign.page),
                          style: LavkooType.note
                              .copyWith(color: palette.secondText)),
                      const SizedBox(height: 6),
                      PlatformAdminTag(
                          label:
                              getTranslated('platform_admin_draft', context)!,
                          color: palette.warning),
                    ]),
              ),
            ]),
            if ((campaign.startsAt, campaign.endsAt)
                case (final DateTime from, final DateTime until)) ...<Widget>[
              const SizedBox(height: 16),
              PlatformSeasonSheet(from: from.toLocal(), until: until.toLocal()),
              const SizedBox(height: 10),
              Text(DayNames.range(context, from.toLocal(), until.toLocal()),
                  textAlign: TextAlign.center,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
            ],
          ]),
    );
  }
}

class _NewCampaignPage extends StatefulWidget {
  final PlatformAdminCampaignDraftsController part;
  final VoidCallback onBack;

  const _NewCampaignPage({required this.part, required this.onBack});

  @override
  State<_NewCampaignPage> createState() => _NewCampaignPageState();
}

class _NewCampaignPageState extends State<_NewCampaignPage> {
  static const Duration _week = Duration(days: 7);

  final TextEditingController _name = TextEditingController();
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late String _page = widget.part.pages.first;
  late DateTime _from = _today.add(const Duration(days: 1));
  late DateTime _until = _from.add(_week);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final PlatformNewCampaign campaign = PlatformNewCampaign(
        name: _name.text, page: _page, from: _from, until: _until);
    final bool isDone = await carryOutPlatformAct(
      context,
      part: widget.part,
      title: getTranslated('platform_admin_new_campaign', context)!,
      question:
          '${getTranslated('platform_admin_new_campaign_question', context)!}\n${PlatformAdminTexts.marketName(context, widget.part.session.market)}',
      act: () => widget.part.draft(campaign),
      done: getTranslated('platform_admin_draft_saved', context)!,
    );
    if (isDone) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final PlatformAdminFailure? refusal = widget.part.refusal;
    final List<String> refused = refusal?.fields ?? const <String>[];

    return PlatformInsidePage(
      title: getTranslated('platform_admin_new_campaign', context)!,
      note: PlatformAdminTexts.marketName(context, widget.part.session.market),
      onBack: widget.onBack,
      hasUnsaved: _name.text.isNotEmpty,
      foot: PlatformFormFoot(
        text: getTranslated('platform_admin_save_draft', context)!,
        isBusy: widget.part.isWriting,
        onPressed: _name.text.trim().isEmpty ? null : _save,
      ),
      children: <Widget>[
        if (refusal != null) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 14)
        ],
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          PlatformPageMap(place: _page, width: 84),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PlatformTextField(
                    name:
                        getTranslated('platform_admin_campaign_name', context)!,
                    controller: _name,
                    isRequired: true,
                    most: 120,
                    error:
                        PlatformAdminTexts.fieldError(context, refused, 'name'),
                    onChanged: (_) => setState(() {}),
                  ),
                  LavkooSelectWidget<String>(
                    label:
                        getTranslated('platform_admin_campaign_page', context)!,
                    isRequired: true,
                    options: <String, String>{
                      for (final String page in widget.part.pages)
                        page: PlatformAdminTexts.shopPage(context, page),
                    },
                    chosen: _page,
                    onChosen: (String page) => setState(() => _page = page),
                  ),
                ]),
          ),
        ]),
        const SizedBox(height: 22),
        PlatformAdminPanel(
            child: PlatformSeasonSheet(
                from: _from, until: _until, isQuiet: false)),
        const SizedBox(height: 18),
        PlatformDayField(
          name: getTranslated('start_date', context)!,
          day: _from,
          first: _today,
          onChosen: (DateTime day) => setState(() {
            _from = day;
            if (!_until.isAfter(day)) _until = day.add(const Duration(days: 1));
          }),
        ),
        PlatformDayField(
          name: getTranslated('end_date', context)!,
          day: _until,
          first: _from.add(const Duration(days: 1)),
          onChosen: (DateTime day) => setState(() => _until = day),
        ),
      ],
    );
  }
}
