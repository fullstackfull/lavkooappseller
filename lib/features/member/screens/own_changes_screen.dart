import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_changes_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop is asked to change, beside what customers see now, and what can be done about it.
class OwnChangesScreen extends StatefulWidget {
  const OwnChangesScreen({super.key});

  @override
  State<OwnChangesScreen> createState() => _OwnChangesScreenState();
}

class _OwnChangesScreenState extends State<OwnChangesScreen> {
  bool _isOpening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberController>().readChanges();
    });
  }

  Future<void> _act(Future<MemberAnswer> Function() act) async {
    final MemberAnswer answer = await act();
    if (!mounted) return;
    tellMember(context, answer);
    if (answer.isTaken) Navigator.of(context).pop();
  }

  Future<void> _lookAtIt(MemberController desk) async {
    setState(() => _isOpening = true);
    final MemberAnswer answer = await desk.addressToLookAt();
    if (!mounted) return;
    setState(() => _isOpening = false);
    answer.isTaken
        ? openOutside(context, '${answer.body['address']}')
        : tellMember(context, answer);
  }

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnChangesBeside? beside = desk.beside;

    return Scaffold(
      appBar: LavkooPageBarWidget(
        name: getTranslated('member_what_changes', context)!,
        onBack: () => Navigator.of(context).maybePop(),
        offers: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: LavkooRoundButtonWidget(
            icon: Icons.visibility_outlined,
            label: getTranslated('member_see_it_as_it_would_be', context)!,
            isBusy: _isOpening,
            onTap: () => _lookAtIt(desk),
          ),
        ),
      ),
      bottomNavigationBar: _acts(desk),
      body: beside == null
          ? LavkooUnreadWidget(
              why: desk.whyNotRead(MemberPart.changes),
              again: desk.readChanges,
              waiting: const LavkooBonesWidget(count: 5),
            )
          : beside.isNothing
              ? LavkooEmptyWidget(
                  scene: LavkooScene.shelf,
                  title: getTranslated('member_nothing_waits', context)!)
              : ListView(
                  padding: const EdgeInsets.only(bottom: 28),
                  children: _parts(beside),
                ),
    );
  }

  Widget? _acts(MemberController desk) {
    final OwnChanges changes = desk.page!.changes;
    if (changes.isLocked) {
      return LavkooBottomBarWidget(children: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated('member_take_back', context)!,
          isBusy: desk.isBusy,
          onPressed: () => _act(desk.takeBack),
        ),
      ]);
    }
    if (!changes.canBeSent) return null;

    return LavkooBottomBarWidget(children: <Widget>[
      OutlinedButton(
        onPressed: desk.isBusy
            ? null
            : () => LavkooAskWidget.show(
                  context,
                  title: getTranslated('member_throw_away_ask', context)!,
                  note: getTranslated('member_throw_away_note', context)!,
                  action: getTranslated('member_throw_away', context)!,
                  onYes: () => _act(desk.throwAway),
                ),
        child: Text(getTranslated('member_throw_away', context)!),
      ),
      LavkooBusyButtonWidget(
        text: getTranslated('member_send', context)!,
        isBusy: desk.isBusy,
        onPressed: () => _act(desk.sendToTheShop),
      ),
    ]);
  }

  List<Widget> _parts(OwnChangesBeside beside) => <Widget>[
        if (beside.words.isNotEmpty) ...<Widget>[
          _title('member_words'),
          for (final NowAndThen line in beside.words) _NowAndThen(line: line),
        ],
        if (beside.pictures.isNotEmpty) ...<Widget>[
          _title('member_pictures'),
          for (final NowAndThen line in beside.pictures)
            _NowAndThen(line: line, isPicture: true),
        ],
        if (beside.look.isNotEmpty) ...<Widget>[
          _title('member_look'),
          for (final NowAndThen line in beside.look) _NowAndThen(line: line),
        ],
        if (beside.networks.isNotEmpty) ...<Widget>[
          _title('member_networks'),
          for (final NowAndThen line in beside.networks)
            _NowAndThen(line: line),
        ],
        if (beside.goods.isNotEmpty) ...<Widget>[
          _title('member_my_products'),
          for (final ListBeside list in beside.goods) _TheList(list: list),
        ],
      ];

  Widget _title(String word) =>
      LavkooSectionTitleWidget(title: getTranslated(word, context)!);
}

/// One thing: what stands there now in the shade, and under it what would stand there.
class _NowAndThen extends StatelessWidget {
  const _NowAndThen({required this.line, this.isPicture = false});

  final NowAndThen line;
  final bool isPicture;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(listed(context, <String?>[line.name, line.language]),
                style: LavkooType.label.copyWith(color: palette.text)),
            const SizedBox(height: 12),
            if (isPicture)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: <Widget>[
                  Expanded(child: _side(context, isThen: false)),
                  Expanded(child: _side(context, isThen: true)),
                ],
              )
            else ...<Widget>[
              _side(context, isThen: false),
              const SizedBox(height: 12),
              _side(context, isThen: true),
            ],
          ],
        ),
      ),
    );
  }

  Widget _side(BuildContext context, {required bool isThen}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? said = isThen ? line.then : line.now;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: <Widget>[
        Text(getTranslated(isThen ? 'member_then' : 'member_now', context)!,
            style: LavkooType.small
                .copyWith(color: isThen ? palette.success : palette.mutedText)),
        if (isPicture && said != null)
          LavkooPhotoWidget(url: said, width: double.infinity, height: 104)
        else
          Text(said ?? getTranslated('member_nothing_there', context)!,
              style: LavkooType.note.copyWith(
                  height: 1.55,
                  color: isThen ? palette.text : palette.mutedText)),
      ],
    );
  }
}

class _TheList extends StatelessWidget {
  const _TheList({required this.list});

  final ListBeside list;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: <Widget>[
                Text(list.title,
                    style: LavkooType.label.copyWith(color: palette.text)),
                Text(
                    getTranslated(
                        switch (list.state) {
                          'new' => 'member_list_is_new',
                          'gone' => 'member_list_goes',
                          _ => 'member_list_changes',
                        },
                        context)!,
                    style: LavkooType.small.copyWith(
                        color: list.state == 'gone'
                            ? palette.error
                            : palette.secondText)),
              ],
            ),
          ),
          for (final ProductBeside product in list.products)
            LavkooProductRowWidget(
              url: product.picture,
              name: product.name,
              note: listed(context, <String?>[
                if (product.isNew)
                  getTranslated('member_product_is_new', context),
                if (product.isNew || product.isBesideChanged)
                  switch (product.beside) {
                    BesideKind.picture =>
                      getTranslated('member_with_a_picture', context),
                    BesideKind.film ||
                    BesideKind.link =>
                      getTranslated('member_with_a_film', context),
                    null => product.isBesideChanged
                        ? getTranslated('member_beside_goes', context)
                        : null,
                  },
                product.says,
              ]),
            ),
          if (list.gone.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                  getTranslated('member_products_go', context)!
                      .replaceFirst('{names}', listed(context, list.gone)),
                  style: LavkooType.note
                      .copyWith(height: 1.55, color: palette.error)),
            ),
        ],
      ),
    );
  }
}
