import 'package:flutter/widgets.dart';

/// The amounts below are in the currency that is named, whichever market the shop works in: an order of the Emirates opened from the statement
/// of a shop that works in Saudi Arabia is in dirhams. Nothing changes where no currency is named.
class AmountsInWidget extends InheritedWidget {
  final String? currencyCode;

  const AmountsInWidget(
      {super.key, required this.currencyCode, required super.child});

  static String? of(BuildContext context) {
    final String? code = context
        .getInheritedWidgetOfExactType<AmountsInWidget>()
        ?.currencyCode
        ?.trim();

    return code == null || code.isEmpty ? null : code;
  }

  @override
  bool updateShouldNotify(AmountsInWidget oldWidget) =>
      oldWidget.currencyCode != currencyCode;
}
