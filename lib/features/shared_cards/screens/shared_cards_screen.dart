import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/controllers/shared_card_controller.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/domain/models/shared_offer.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/widgets/find_the_same_sheet.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/widgets/shared_rows_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The products of the shop that other sellers have too: customers see such an article once and choose the seller.
class SharedCardsScreen extends StatefulWidget {
  const SharedCardsScreen({super.key});

  @override
  State<SharedCardsScreen> createState() => _SharedCardsScreenState();
}

class _SharedCardsScreenState extends State<SharedCardsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SharedCardController>().choose(ofRequests: false);
      }
    });
  }

  Future<void> _ask() async {
    final bool? isSent =
        await showLavkooSheet<bool>(context, (_) => const FindTheSameSheet());
    if (!mounted || isSent != true) return;
    showCustomSnackBarWidget(
        getTranslated('we_look_at_it_and_tell_you_here', context), context,
        isError: false);
    await context.read<SharedCardController>().choose(ofRequests: true);
  }

  Future<void> _tell(Future<String?> done) async {
    final String? whyNot = await done;
    if (mounted && whyNot != null) showCustomSnackBarWidget(whyNot, context);
  }

  void _leave(SharedOffer offer) => LavkooAskWidget.show(context,
      title: getTranslated('leave_the_card', context)!,
      note: getTranslated('your_product_stands_alone_again', context)!,
      action: getTranslated('leave_the_card', context)!,
      onYes: () => _tell(context.read<SharedCardController>().leave(offer)));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('products_others_sell_too', context)),
        bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
          FilledButton(
              onPressed: _ask,
              child: Text(getTranslated('i_sell_this_too', context)!)),
        ]),
        body: Consumer<SharedCardController>(
          builder: (BuildContext context, SharedCardController shared, _) =>
              RefreshIndicator(
            onRefresh: shared.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                LavkooSegmentsWidget<bool>(
                  segments: <bool, String>{
                    false: getTranslated('your_offers', context)!,
                    true: getTranslated('your_requests', context)!,
                  },
                  chosen: shared.isOfRequests,
                  onChosen: (bool ofRequests) =>
                      shared.choose(ofRequests: ofRequests),
                ),
                const SizedBox(height: 22),
                ..._list(context, shared),
              ],
            ),
          ),
        ),
      );

  List<Widget> _list(BuildContext context, SharedCardController shared) {
    final List<Widget> rows = shared.isOfRequests
        ? <Widget>[
            for (final SharedRequest one in shared.requests)
              SharedRequestWidget(
                  key: ValueKey<String>('request ${one.id}'),
                  request: one,
                  onWithdraw: shared.isSending
                      ? null
                      : () => _tell(shared.withdraw(one))),
          ]
        : <Widget>[
            for (final SharedOffer one in shared.offers)
              SharedOfferWidget(
                  key: ValueKey<String>('offer ${one.id}'),
                  offer: one,
                  onLeave: shared.isSending ? null : () => _leave(one)),
          ];
    if (rows.isEmpty) {
      return <Widget>[
        if (shared.isLoading)
          const LavkooBonesWidget(height: 110, count: 3)
        else
          LavkooUnreadWidget(
            why: shared.whyNotRead(),
            again: shared.load,
            waiting: LavkooEmptyWidget(
                scene: LavkooScene.searchNone,
                title: getTranslated(
                    shared.isOfRequests
                        ? 'you_asked_for_nothing_yet'
                        : 'none_of_your_products_stands_beside_another_yet',
                    context)!,
                note: getTranslated(
                    'say_which_of_your_products_others_sell_too', context)),
          ),
      ];
    }

    return <Widget>[
      for (final Widget row in rows)
        Padding(padding: const EdgeInsets.only(bottom: 20), child: row),
      if (shared.hasMore)
        TextButton(
            onPressed: shared.isLoading ? null : shared.more,
            child: Text(getTranslated('see_more', context)!)),
      if (!shared.isOfRequests) _Rule(shared.order),
    ];
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.order);

  final List<String> order;

  static const Set<String> _known = <String>{'price', 'rating', 'age'};

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 8),
          Text(getTranslated('which_offer_stands_first', context)!,
              style: LavkooType.label.copyWith(color: palette.text)),
          const SizedBox(height: 4),
          Text(
              <String>[
                for (final (int place, String what) in <String>[
                  'it_can_be_bought_now',
                  for (final String what in order)
                    if (_known.contains(what)) 'card_order_$what'
                ].indexed)
                  '${place + 1}. ${getTranslated(what, context)}',
                getTranslated('no_seller_can_pay_for_a_place', context)!,
              ].join('\n'),
              style: LavkooType.note.copyWith(
                  fontSize: 13, height: 1.8, color: palette.secondText)),
        ]);
  }
}
