import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A product as its stock: its bottle in a niche, as full as its shelf, how many pieces are left, and
/// what it is called.
class LavkooStockNicheWidget extends StatelessWidget {
  const LavkooStockNicheWidget({
    super.key,
    required this.product,
    required this.left,
    required this.limit,
    required this.name,
    this.brand,
    this.note,
    this.onTap,
    this.onMore,
    this.width = 112,
    this.isRunningLow,
  });

  /// Its number in the shop, by which it always stands in the same bottle.
  final int product;
  final int left;

  /// How many pieces the shop calls few, or zero where it has not said so. At it the bottle is a quarter
  /// full.
  final int limit;
  final String? name;
  final String? brand;

  /// How long that lasts, or when more of it comes.
  final String? note;
  final VoidCallback? onTap;

  /// What else can be done with it, behind three dots beside the arch.
  final VoidCallback? onMore;
  final double width;

  /// Where the page knows it better than the number of the shop.
  final bool? isRunningLow;

  /// What stands on a shelf of its own is there because it runs low, unless the shop's number says otherwise.
  LavkooLevel get _state => LavkooVesselWidget.stateOf(left, limit,
      isRunningLow: isRunningLow ?? (limit <= 0 ? true : null));

  /// Where nobody named the number that is few, what runs low is as full as a bottle at that number.
  int get _few => limit <= 0 && _state == LavkooLevel.low ? left : limit;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: Stack(children: <Widget>[
          MergeSemantics(
            child: LavkooPressWidget(onTap: onTap, child: _shelf(context)),
          ),
          if (onMore != null)
            PositionedDirectional(
                top: 0, end: 0, child: _More(onMore: onMore!, name: name)),
        ]),
      );

  Widget _shelf(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isPlenty = _state == LavkooLevel.plenty;
    final Color tone = isPlenty ? palette.text : palette.warning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LavkooNicheWidget(
          width: width,
          glow: isPlenty ? null : palette.accent,
          child: LavkooVesselWidget(
              product: product,
              left: left,
              limit: _few,
              isRunningLow: _state == LavkooLevel.low),
        ),
        const SizedBox(height: 8),
        Row(spacing: 6, children: <Widget>[
          LavkooFigureText(left.grouped, size: 20, color: tone),
          Expanded(
            child: Text(
                getTranslated(
                    left > 0 ? 'left_in_stock' : 'stock_gone_one', context)!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.small.copyWith(color: tone)),
          ),
        ]),
        LavkooProductNameWidget(
            name: name,
            brand: brand,
            style: LavkooType.note.copyWith(color: palette.secondText)),
        if (note != null)
          Text(note!, style: LavkooType.small.copyWith(color: tone)),
      ],
    );
  }
}

/// The dots stand in the corner that the arch leaves free.
class _More extends StatelessWidget {
  const _More({required this.onMore, required this.name});

  final VoidCallback onMore;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final String actions = getTranslated('actions', context)!;
    void open() {
      LavkooHaptics.light();
      onMore();
    }

    return Semantics(
      button: true,
      label: '$actions, ${lavkooProductName(name)}',
      excludeSemantics: true,
      onTap: open,
      child: Tooltip(
        message: actions,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: Container(
            width: LavkooShape.touch,
            height: LavkooShape.touch,
            alignment: AlignmentDirectional.topEnd,
            child: Icon(Icons.more_vert_rounded,
                size: 20, color: LavkooPalette.of(context).mutedText),
          ),
        ),
      ),
    );
  }
}
