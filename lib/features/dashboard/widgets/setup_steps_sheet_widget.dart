import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_goal_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_screen.dart';
import 'package:syriacosmeticsmanger/features/wallet/screens/wallet_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

Future<void> openTheSetupSteps(BuildContext context) =>
    showLavkooSheet<void>(context, (_) => const SetupStepsSheetWidget());

/// What is left before a new shop works fully. A step leads to its page and counts as done once it was
/// opened.
class SetupStepsSheetWidget extends StatelessWidget {
  const SetupStepsSheetWidget({super.key});

  static Widget? _pageOf(String step) => switch (step) {
        'shop_setup' => const ShopScreen(tabIndex: 0),
        'order_setup' => const ShopScreen(tabIndex: 2),
        'withdraw_setup' => const WalletScreen(),
        'add_new_product' => const AddProductTabView(fromHome: false),
        'payment_information' => const ShopScreen(tabIndex: 1),
        _ => null,
      };

  void _open(BuildContext context, String step) {
    final ShopController shop =
        Provider.of<ShopController>(context, listen: false);
    final NavigatorState navigator = Navigator.of(context)..pop();
    final Widget? page = _pageOf(step);
    if (page != null) {
      navigator.push(MaterialPageRoute<void>(builder: (_) => page));
    }
    if (shop.shopModel?.setupStepsLeft.contains(step) ?? false) {
      shop.updateTutorialFlow(step);
      shop.updateSetupGuideApp(step, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ShopModel? shop = context.watch<ShopController>().shopModel;
    final List<String> steps =
        shop?.setupGuideApp?.keys.toList() ?? const <String>[];
    final List<String> left = shop?.setupStepsLeft ?? const <String>[];
    final String done = getTranslated('steps_done', context)!
        .replaceFirst('{done}', '${steps.length - left.length}')
        .replaceFirst('{all}', '${steps.length}');

    return LavkooSheetWidget(
      title: getTranslated('setup_start_your_selling', context)!,
      actions: <Widget>[
        if (left.isNotEmpty)
          CustomButtonWidget(
              btnTxt: getTranslated('lets_start', context),
              onTap: () => _open(context, left.first)),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('setup_and_start_managing', context)!,
                style: LavkooType.note.copyWith(color: palette.secondText)),
            const SizedBox(height: 16),
            if (steps.isNotEmpty) ...<Widget>[
              LavkooGoalWidget(
                  part: (steps.length - left.length) / steps.length,
                  spoken: done),
              const SizedBox(height: 7),
              ExcludeSemantics(
                child: Text(done,
                    style:
                        LavkooType.small.copyWith(color: palette.secondText)),
              ),
              const SizedBox(height: 12),
            ],
            for (final (int index, String step) in steps.indexed) ...<Widget>[
              if (index > 0) const Divider(height: 1),
              Semantics(
                checked: !left.contains(step),
                child: LavkooRowWidget(
                    leading: Icon(
                        left.contains(step)
                            ? Icons.radio_button_unchecked_rounded
                            : Icons.check_circle_rounded,
                        size: 23,
                        color: left.contains(step)
                            ? palette.mutedText
                            : palette.success),
                    title: getTranslated(step, context)!,
                    onTap: () => _open(context, step)),
              ),
            ],
          ]),
    );
  }
}

/// A ring that closes as the steps of setting the shop up are done.
class SetupRingWidget extends StatelessWidget {
  const SetupRingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ShopModel? shop = context.watch<ShopController>().shopModel;
    final int steps = shop?.setupGuideApp?.length ?? 0;
    final int left = shop?.setupStepsLeft.length ?? 0;

    return SizedBox.square(
      dimension: LavkooShape.touch,
      child: Stack(alignment: Alignment.center, children: <Widget>[
        SizedBox.expand(
          child: CircularProgressIndicator(
              value: steps == 0 ? 0 : (steps - left) / steps,
              strokeWidth: 3,
              strokeCap: StrokeCap.round,
              backgroundColor: palette.border,
              color: palette.accent),
        ),
        Icon(Icons.checklist_rounded, size: 21, color: palette.primary),
      ]),
    );
  }
}
