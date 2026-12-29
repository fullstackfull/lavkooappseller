import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The tabs that stand up from the two sheets of a file. The sheet that lies on top is one with its tab; a sheet that is filled wears
/// a check in place of its number.
class TabsOfTheFileWidget extends StatelessWidget {
  const TabsOfTheFileWidget({
    super.key,
    required this.isAccountOpen,
    required this.isAccountFull,
    required this.isShopFull,
    required this.onAccount,
    required this.onShop,
  });

  final bool isAccountOpen;
  final bool isAccountFull;
  final bool isShopFull;
  final VoidCallback onAccount;
  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 6,
            children: <Widget>[
              _tab(context,
                  number: '1',
                  words: 'your_account',
                  isOpen: isAccountOpen,
                  isFull: isAccountFull,
                  onTap: onAccount),
              _tab(context,
                  number: '2',
                  words: 'my_shop',
                  isOpen: !isAccountOpen,
                  isFull: isShopFull,
                  onTap: onShop),
            ]),
      );

  Widget _tab(
    BuildContext context, {
    required String number,
    required String words,
    required bool isOpen,
    required bool isFull,
    required VoidCallback onTap,
  }) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Flexible(
      child: Semantics(
        button: true,
        selected: isOpen,
        child: Material(
          color: isOpen ? palette.surface : palette.strongFill,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: isOpen ? 56 : LavkooShape.touch,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 9,
                  children: <Widget>[
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isFull ? palette.successSoft : palette.fill),
                      child: isFull
                          ? Icon(Icons.check_rounded,
                              size: 17, color: palette.success)
                          : Text(number,
                              style: LavkooType.words(
                                  14, FontWeight.w800, palette.text)),
                    ),
                    Flexible(
                      child: Text(getTranslated(words, context)!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LavkooType.words(
                              15,
                              isOpen ? FontWeight.w800 : FontWeight.w600,
                              isOpen ? palette.text : palette.secondText)),
                    ),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
