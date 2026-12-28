import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/market_flag_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_doorway.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// All markets, or one of the markets the server lists for this admin, as the doors of one street: a flag in each, and light in
/// the one that is in view. It is the same choice on every screen that has one, so it is made once and kept.
class PlatformMarketSelector extends StatelessWidget {
  const PlatformMarketSelector(
      {super.key, required this.controller, required this.onChanged});

  final PlatformAdminController controller;

  /// What the screen asks for again once the choice has been made.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => LavkooChoicesWidget<String>(
        padding: EdgeInsets.zero,
        clipBehavior: Clip.none,
        spacing: 4,
        chosen: controller.market,
        choices: <String, String>{
          PlatformMarketCode.all: PlatformAdminTexts.allMarkets(context,
              restricted: controller.isRestricted),
          for (final String code in controller.marketCodes)
            code: PlatformAdminTexts.marketName(context, code),
        },
        onChosen: (String market) {
          controller.selectMarket(market);
          onChanged();
        },
        drawnAs: (String market, String name,
                {required bool isChosen, required VoidCallback onTap}) =>
            _Door(
          flags: market == PlatformMarketCode.all
              ? controller.marketCodes.take(3).toList()
              : <String>[market],
          name: name,
          isChosen: isChosen,
          onTap: onTap,
        ),
      );
}

class _Door extends StatelessWidget {
  const _Door(
      {required this.flags,
      required this.name,
      required this.isChosen,
      required this.onTap});

  /// One, or the first of them all behind each other.
  final List<String> flags;
  final String name;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      selected: isChosen,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        onTap: () {
          if (!isChosen) LavkooHaptics.selection();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 62),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
            child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              PlatformDoorway(
                  isLit: isChosen,
                  child: flags.isEmpty
                      ? Icon(Icons.public_rounded,
                          size: 26,
                          color: isChosen ? palette.onPrimary : palette.primary)
                      : _hung()),
              const SizedBox(height: 7),
              Text(name,
                  style: LavkooType.small.copyWith(
                      height: 1.3,
                      color: isChosen ? palette.text : palette.mutedText)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _hung() => flags.length == 1
      ? MarketFlagWidget(code: flags.single, width: 27)
      : SizedBox(
          width: 34,
          height: 29,
          child: Stack(children: <Widget>[
            for (final (int behind, String code)
                in flags.indexed.toList().reversed)
              PositionedDirectional(
                  start: behind * 6,
                  top: (2 - behind) * 6,
                  child: MarketFlagWidget(code: code, width: 22)),
          ]),
        );
}
