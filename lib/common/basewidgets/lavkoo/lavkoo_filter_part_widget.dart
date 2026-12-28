import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A part of a filter: its name and what can be chosen there. A long one shows its first few until the
/// rest are asked for.
class LavkooFilterPartWidget extends StatelessWidget {
  const LavkooFilterPartWidget({
    super.key,
    required this.title,
    required this.children,
    this.onMore,
    this.isOpen = true,
    this.shownWhenClosed = 6,
  });

  /// Already in the words of the reader.
  final String title;
  final List<Widget> children;
  final VoidCallback? onMore;
  final bool isOpen;
  final int shownWhenClosed;

  @override
  Widget build(BuildContext context) {
    final bool isLong = onMore != null && children.length > shownWhenClosed;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 10),
            child: Semantics(
              header: true,
              child: Text(title,
                  style: robotoBold.copyWith(
                      fontSize: 14.5, color: LavkooPalette.of(context).text)),
            ),
          ),
          Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
            ...isLong && !isOpen ? children.take(shownWhenClosed) : children,
            if (isLong)
              LavkooChipWidget(
                onTap: onMore!,
                isChosen: null,
                icon: isOpen ? Icons.remove_rounded : Icons.add_rounded,
                label: isOpen
                    ? getTranslated('see_less', context)!
                    : '${getTranslated('see_more', context)!} (${children.length - shownWhenClosed})',
              ),
          ]),
        ]);
  }
}
