import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_networks.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/screens/edit_own_page_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_advice_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_look_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_networks_screen.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_settings_sheet.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/share_own_page.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/where_the_changes_are_widget.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The page as customers see it, where the changes to it are, and the ways to write new ones.
class OwnPageScreen extends StatelessWidget {
  const OwnPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnPage page = desk.page!;
    final OwnParts parts = page.parts;
    final bool mayWrite = parts.words || parts.pictures;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: LavkooPageBarWidget(
        name: getTranslated('member_my_page', context)!,
        offers: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: LavkooRoundButtonWidget(
            icon: Icons.settings_outlined,
            label: getTranslated('settings', context)!,
            onTap: () => askMember<void>(context, const MemberSettingsSheet()),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: desk.readAgain,
        child: ListView(
          padding: const EdgeInsets.only(
              top: 8, bottom: Dimensions.floatingNavClearance),
          children: <Widget>[
            _ThePage(page: page),
            const SizedBox(height: 16),
            const WhereTheChangesAreWidget(),
            if (mayWrite || parts.look || page.networks != null)
              LavkooRowsWidget(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                title: getTranslated('member_change_the_page', context),
                children: <Widget>[
                  if (mayWrite)
                    LavkooRowWidget(
                      icon: Icons.edit_outlined,
                      title: getTranslated(
                          !parts.pictures
                              ? 'member_words'
                              : !parts.words
                                  ? 'member_pictures'
                                  : 'member_words_and_pictures',
                          context)!,
                      note: getTranslated(
                          'member_words_and_pictures_note', context),
                      onTap: desk.isLocked
                          ? null
                          : () => openForMember<void>(
                              context, const EditOwnPageScreen()),
                    ),
                  if (parts.look)
                    LavkooRowWidget(
                      icon: Icons.palette_outlined,
                      title: getTranslated('member_look', context)!,
                      note: getTranslated('member_look_note', context),
                      onTap: desk.isLocked
                          ? null
                          : () => openForMember<void>(
                              context, const OwnLookScreen()),
                    ),
                  if (page.networks case final OwnNetworks networks)
                    LavkooRowWidget(
                      icon: Icons.alternate_email_rounded,
                      title: getTranslated('member_networks', context)!,
                      note: getTranslated('member_networks_note', context),
                      onTap: networks.waits && desk.isLocked
                          ? null
                          : () => openForMember<void>(
                              context, const OwnNetworksScreen()),
                    ),
                ],
              ),
            if (parts.advice)
              LavkooRowsWidget(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                children: <Widget>[
                  LavkooRowWidget(
                    icon: Icons.lightbulb_outline_rounded,
                    title: getTranslated('member_advice', context)!,
                    note: getTranslated('member_advice_row_note', context),
                    onTap: () =>
                        openForMember<void>(context, const OwnAdviceScreen()),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ThePage extends StatelessWidget {
  const _ThePage({required this.page});

  final OwnPage page;

  static const double _cover = 132;
  static const double _face = 76;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        buttons: <Widget>[
          if (page.isShown && page.address != null)
            LavkooRoundButtonWidget(
              icon: Icons.north_east_rounded,
              label: getTranslated('member_look_at_my_page', context)!,
              look: LavkooRoundLook.lamp,
              onTap: () => openOutside(context, page.address!),
            ),
        ],
        child: Builder(builder: _inside),
      );

  Widget _send(BuildContext context, String share) => Builder(
        builder: (BuildContext context) => FilledButton.icon(
          onPressed: context.watch<MemberController>().isBusy
              ? null
              : () => shareOwnPage(context, share),
          icon: const Icon(Icons.ios_share_rounded, size: 19),
          label: Text(getTranslated('member_share_my_page', context)!),
        ),
      );

  Widget _inside(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // The button of the cut corner needs its room beside the face.
        Row(children: <Widget>[
          LavkooFaceWidget(name: page.name, address: page.avatar, size: _face),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: <Widget>[
                  LavkooNameText(page.name,
                      maxLines: 2,
                      style: LavkooType.words(22, FontWeight.w800, palette.text)
                          .copyWith(height: 1.3)),
                  if (page.typeName case final String type)
                    Text(type,
                        style: LavkooType.small
                            .copyWith(color: palette.secondText)),
                ],
              ),
            ),
          ),
        ]),
        if (page.headline case final String headline) ...<Widget>[
          const SizedBox(height: 14),
          Text(headline,
              style: LavkooType.note
                  .copyWith(height: 1.55, color: palette.secondText)),
        ],
        if (page.cover case final String cover) ...<Widget>[
          const SizedBox(height: 16),
          LavkooPhotoWidget(url: cover, width: double.infinity, height: _cover),
        ],
        const SizedBox(height: 16),
        LavkooPillWidget(
          text: getTranslated(
              page.isShown
                  ? 'member_customers_see_it'
                  : 'member_customers_do_not_see_it',
              context)!,
          color: page.isShown ? palette.success : palette.mutedText,
        ),
        if (page.share case final String share) ...<Widget>[
          const SizedBox(height: 16),
          _send(context, share),
        ],
      ],
    );
  }
}
