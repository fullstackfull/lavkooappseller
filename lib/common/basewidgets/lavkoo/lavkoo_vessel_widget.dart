import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';

/// The bottle a product always stands in, as full as the stock of it. At the number the shop calls few it is a
/// quarter full; a shop that has named none has a full one at forty pieces.
class LavkooVesselWidget extends StatelessWidget {
  const LavkooVesselWidget({
    super.key,
    required this.product,
    required this.left,
    this.limit = 0,
    this.height = 97,
    this.isRunningLow,
  });

  /// Its number in the shop, by which it is always the same bottle.
  final int? product;
  final int left;

  /// How many pieces the shop calls few, or zero where it has not said so.
  final int limit;
  final double height;

  /// Where the server has said that it runs low, whatever the number of the shop.
  final bool? isRunningLow;

  static const int _full = 40;

  /// How many pieces fill the bottle of a shop that calls [limit] pieces few.
  static int fullAt(int limit) => limit > 0 ? limit * 4 : _full;

  static double levelOf(int left, int limit) =>
      left <= 0 ? 0 : (left / fullAt(limit)).clamp(.06, 1).toDouble();

  static LavkooLevel stateOf(int left, int limit, {bool? isRunningLow}) =>
      left <= 0
          ? LavkooLevel.gone
          : isRunningLow ?? (limit > 0 && left <= limit)
              ? LavkooLevel.low
              : LavkooLevel.plenty;

  @override
  Widget build(BuildContext context) => LavkooBottleWidget(
        bottle: LavkooBottle.ofProduct(product),
        level: levelOf(left, limit),
        state: stateOf(left, limit, isRunningLow: isRunningLow),
        height: height,
      );
}
