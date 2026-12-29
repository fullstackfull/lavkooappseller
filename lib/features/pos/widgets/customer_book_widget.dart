import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Names in the order of their letters on the ruled page of an address book: each letter stands once in the margin, beside
/// the first name that begins with it. The names in the script of the page come before the others.
class CustomerBookWidget<T> extends StatelessWidget {
  const CustomerBookWidget({
    super.key,
    required this.customers,
    required this.nameOf,
    required this.lineOf,
  });

  final List<T> customers;
  final String Function(T customer) nameOf;
  final Widget Function(T customer) lineOf;

  static final RegExp _arabic = RegExp('^[\u0600-\u06ff]');
  static const double _margin = 44;

  String _letterOf(T customer) =>
      nameOf(customer).characters.firstOrNull?.toUpperCase() ?? '';

  List<T> _inOrder(BuildContext context) {
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    int page(T customer) =>
        nameOf(customer).startsWith(_arabic) == isArabic ? 0 : 1;

    return customers.toList()
      ..sort((T one, T other) => page(one) != page(other)
          ? page(one) - page(other)
          : nameOf(one).toLowerCase().compareTo(nameOf(other).toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<T> inOrder = _inOrder(context);

    return Column(children: <Widget>[
      for (final (int place, T customer) in inOrder.indexed)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          SizedBox(
            width: _margin,
            height: CustomerLineWidget.height,
            child: place > 0 &&
                    _letterOf(inOrder[place - 1]) == _letterOf(customer)
                ? null
                : ExcludeSemantics(
                    child: Center(
                      child: Text(_letterOf(customer),
                          style: LavkooType.figure(26, color: palette.accent)),
                    ),
                  ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start:
                      BorderSide(color: palette.accent.withValues(alpha: .45)),
                  bottom: BorderSide(color: palette.border),
                ),
              ),
              child: lineOf(customer),
            ),
          ),
        ]),
    ]);
  }
}

/// One customer in the book: the name and the number, and what is in the wallet where a sale can be paid from it.
class CustomerLineWidget extends StatelessWidget {
  const CustomerLineWidget({
    super.key,
    required this.name,
    required this.onTap,
    this.phone,
    this.note,
    this.wallet,
    this.icon,
    this.isChosen = false,
  });

  static const double height = 68;

  final String name;
  final String? phone;
  final String? note;
  final String? wallet;

  /// For those who have no name to be found by.
  final IconData? icon;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      selected: isChosen,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.inner),
        onTap: () {
          LavkooHaptics.selection();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 4, 8),
            child: Row(spacing: 12, children: <Widget>[
              if (icon case final IconData sign)
                SizedBox.square(
                  dimension: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: palette.fill, shape: BoxShape.circle),
                    child: Icon(sign, size: 22, color: palette.accent),
                  ),
                ),
              Expanded(child: _words(palette)),
              if (wallet case final String balance) _wallet(context, balance),
              if (isChosen)
                Icon(Icons.check_circle_rounded,
                    size: 22, color: palette.accent),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _words(LavkooPalette palette) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LavkooNameText(name,
              maxLines: 1,
              style: LavkooType.words(16, FontWeight.w700, palette.text)),
          if (phone case final String number when number.isNotEmpty)
            Text(number,
                textDirection: TextDirection.ltr,
                style: LavkooType.note.copyWith(color: palette.mutedText))
          else if (note case final String words)
            Text(words,
                style: LavkooType.note.copyWith(color: palette.mutedText)),
        ],
      );

  Widget _wallet(BuildContext context, String balance) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(getTranslated('in_the_wallet', context)!,
            style: LavkooType.small.copyWith(color: palette.mutedText)),
        LavkooFigureText(balance, size: 17, weight: 500, color: palette.text),
      ],
    );
  }
}
