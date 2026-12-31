import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/wholesale/controllers/wholesale_controller.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/models/wholesale_models.dart';
import 'package:syriacosmeticsmanger/features/wholesale/widgets/wholesale_price_sheet.dart';
import 'package:syriacosmeticsmanger/features/wholesale/widgets/wholesale_product_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop's own goods cost the businesses the platform put into groups. The shop sees the groups, never who is in them.
class WholesaleScreen extends StatefulWidget {
  const WholesaleScreen({super.key, required this.mayWrite});

  final bool mayWrite;

  @override
  State<WholesaleScreen> createState() => _WholesaleScreenState();
}

class _WholesaleScreenState extends State<WholesaleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WholesaleController>().load();
    });
  }

  void _askToTakeAway(WholesaleStep step) => LavkooAskWidget.show(context,
      title: getTranslated('take_this_price_away_question', context)!,
      note: getTranslated('the_group_then_pays_what_everybody_pays', context)!,
      action: getTranslated('take_this_price_away', context)!,
      onYes: () => _takeAway(step));

  Future<void> _takeAway(WholesaleStep step) async {
    final (bool isGone, String said) =
        await context.read<WholesaleController>().takeAway(step);
    if (mounted) showCustomSnackBarWidget(said, context, isError: !isGone);
  }

  @override
  Widget build(BuildContext context) {
    final WholesaleController wholesale = context.watch<WholesaleController>();

    return Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('wholesale_prices', context)),
      bottomNavigationBar: widget.mayWrite && wholesale.group != null
          ? LavkooBottomBarWidget(children: <Widget>[
              FilledButton(
                  onPressed: () => showLavkooSheet<void>(
                      context, (_) => const WholesalePriceSheet()),
                  child: Text(getTranslated('write_the_price', context)!)),
            ])
          : null,
      body: RefreshIndicator(
        onRefresh: wholesale.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            if (wholesale.groups.isNotEmpty) ...<Widget>[
              Text(
                  getTranslated(
                      'the_shop_makes_the_groups_and_you_give_them_your_prices',
                      context)!,
                  style: LavkooType.note
                      .copyWith(color: LavkooPalette.of(context).mutedText)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                for (final WholesaleGroup one in wholesale.groups)
                  LavkooChipWidget(
                    label: lavkooApart(one.name),
                    count: one.prices == 0 ? null : one.prices,
                    isChosen: one.id == wholesale.group?.id,
                    onTap: () => wholesale.open(one),
                  ),
              ]),
              const SizedBox(height: 18),
            ],
            ..._list(context, wholesale),
          ],
        ),
      ),
    );
  }

  List<Widget> _list(BuildContext context, WholesaleController wholesale) {
    if (wholesale.products.isEmpty) {
      final bool hasGroups = wholesale.groups.isNotEmpty;

      return <Widget>[
        if (wholesale.isLoading)
          const LavkooBonesWidget(height: 150, count: 3)
        else
          LavkooUnreadWidget(
            why: wholesale.whyNotRead(),
            again: wholesale.load,
            waiting: LavkooEmptyWidget(
                scene: LavkooScene.shelf,
                title: getTranslated(
                    hasGroups
                        ? 'no_price_of_its_own_yet'
                        : 'there_is_no_group_yet',
                    context)!,
                note: getTranslated(
                    hasGroups
                        ? 'give_a_group_its_own_price_for_your_goods_nobody_else_sees_it'
                        : 'the_shop_makes_the_groups_and_you_give_them_your_prices',
                    context)),
          ),
      ];
    }

    return <Widget>[
      for (final WholesaleProduct one in wholesale.products)
        Padding(
          key: ValueKey<int>(one.id),
          padding: const EdgeInsets.only(bottom: 14),
          child: WholesaleProductWidget(
              product: one,
              onTakeAway: widget.mayWrite ? _askToTakeAway : null),
        ),
      if (wholesale.hasMore)
        TextButton(
            onPressed: wholesale.isLoading ? null : wholesale.more,
            child: Text(getTranslated('see_more', context)!)),
    ];
  }
}
