import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/guideline_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// What the parts of the open page are for, told one at a time as one would show it to somebody.
class BusinessSetupGuideline extends StatefulWidget {
  const BusinessSetupGuideline({super.key});

  @override
  State<BusinessSetupGuideline> createState() => _BusinessSetupGuidelineState();
}

class _BusinessSetupGuidelineState extends State<BusinessSetupGuideline> {
  late final List<GuidelineModel> _told =
      switch (context.read<ShopController>().myShopPageIndex) {
    0 => AppConstants.inHouseShopGuidelineList,
    1 => AppConstants.paymentInfoGuidelineList,
    _ => AppConstants.otherSetupGuidelineList,
  };

  int _at = 0;

  bool get _isLast => _at == _told.length - 1;

  void _turnTo(int at) => setState(() => _at = at);

  @override
  Widget build(BuildContext context) {
    return LavkooSheetWidget(
      title: getTranslated('business_setup_guideline', context)!,
      actions: <Widget>[
        if (_at > 0)
          OutlinedButton(
              onPressed: () => _turnTo(_at - 1),
              child: Text(getTranslated('back', context)!)),
        FilledButton(
            onPressed: () =>
                _isLast ? Navigator.pop(context) : _turnTo(_at + 1),
            child: Text(getTranslated(_isLast ? 'done' : 'next', context)!)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooGrowWidget(
            child: AnimatedSwitcher(
              duration: LavkooMotion.of(context).duration,
              child: _Step(
                  key: ValueKey<int>(_at), at: _at + 1, told: _told[_at]),
            ),
          ),
          if (_told.length > 1) _Dots(at: _at, of: _told.length),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({super.key, required this.at, required this.told});

  final int at;
  final GuidelineModel told;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      SizedBox(
        width: 54,
        child: Text('$at',
            style: LavkooType.figure(56, color: palette.accent)
                .copyWith(height: 1)),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: <Widget>[
            Text(getTranslated(told.title, context)!,
                style: LavkooType.title.copyWith(color: palette.text)),
            Text(getTranslated(told.description, context)!,
                style: LavkooType.words(
                        15, FontWeight.w400, palette.secondText)
                    .copyWith(height: 1.65)),
          ],
        ),
      ),
    ]);
  }
}

/// How far the telling is.
class _Dots extends StatelessWidget {
  const _Dots({required this.at, required this.of});

  final int at;
  final int of;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 7,
          children: <Widget>[
            for (int dot = 0; dot < of; dot++)
              AnimatedContainer(
                duration: LavkooMotion.of(context).duration,
                curve: LavkooMotion.curve,
                width: dot == at ? 22 : 7,
                height: 7,
                decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    color: dot == at ? palette.accent : palette.strongFill),
              ),
          ],
        ),
      ),
    );
  }
}
