import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The steps of filling in a product: which of them is open, which are behind it, and a way to each.
class AddProductTitleBar extends StatelessWidget {
  const AddProductTitleBar(
      {super.key, required this.tabController, required this.steps});

  final TabController tabController;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AnimatedBuilder(
      animation: tabController,
      builder: (BuildContext context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <
            Widget>[
          for (final (int index, String step) in steps.indexed)
            Expanded(child: _step(context, palette, index, step)),
        ]),
      ),
    );
  }

  Widget _step(
      BuildContext context, LavkooPalette palette, int index, String step) {
    final int open = tabController.index;
    final bool isOpen = index == open;
    final bool isBehind = index < open;
    final Color line = palette.primary;

    Widget half(bool isThere, bool isWalked) => Expanded(
          child: Container(
              height: 2,
              color: !isThere
                  ? null
                  : isWalked
                      ? line
                      : palette.border),
        );

    return Semantics(
      button: true,
      selected: isOpen,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        onTap: () => tabController.animateTo(index),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: <Widget>[
            Row(children: <Widget>[
              half(index > 0, index <= open),
              AnimatedContainer(
                duration: LavkooMotion.of(context).duration * .6,
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOpen || isBehind ? line : palette.surface,
                  border: Border.all(
                      color: isOpen || isBehind ? line : palette.border,
                      width: 1.5),
                ),
                child: isBehind
                    ? Icon(Icons.check_rounded,
                        size: 17, color: palette.onPrimary)
                    : Text('${index + 1}',
                        style: robotoBold.copyWith(
                            fontSize: 13,
                            height: 1.2,
                            color: isOpen
                                ? palette.onPrimary
                                : palette.mutedText)),
              ),
              half(index < steps.length - 1, index < open),
            ]),
            const SizedBox(height: 6),
            Text(step,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: (isOpen ? robotoBold : robotoRegular).copyWith(
                    fontSize: 12.5,
                    color: isOpen ? palette.text : palette.mutedText)),
          ]),
        ),
      ),
    );
  }
}
