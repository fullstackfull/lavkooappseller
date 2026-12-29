import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ring_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/features/finance_control/controllers/finance_control_controller.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/models/finance_control_models.dart';
import 'package:syriacosmeticsmanger/features/finance_control/widgets/price_tag_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The floor under the seller's own prices: it is drawn as the floor of a shelf, solid once it is switched
/// on.
///
/// Two states are said out loud because the switch alone looks like working protection: a floor that is on
/// with nothing in it refuses nothing, and a margin over a catalogue with no recorded costs can speak
/// about none of it.
class PriceFloorPartWidget extends StatefulWidget {
  const PriceFloorPartWidget(
      {super.key, required this.finance, required this.policy});

  final FinanceControlController finance;
  final PricingPolicyModel policy;

  @override
  State<PriceFloorPartWidget> createState() => _PriceFloorPartWidgetState();
}

class _PriceFloorPartWidgetState extends State<PriceFloorPartWidget>
    with AutomaticKeepAliveClientMixin {
  late final TextEditingController _minMargin = TextEditingController(
      text: widget.policy.minMarginPercent?.toString() ?? '');
  late final TextEditingController _minPrice =
      TextEditingController(text: widget.policy.minPrice?.toString() ?? '');

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _minMargin.dispose();
    _minPrice.dispose();
    super.dispose();
  }

  void _keep({required bool isOn}) => widget.finance.savePricingPolicy(
        minMarginPercent: double.tryParse(_minMargin.text),
        minPrice: double.tryParse(_minPrice.text),
        enforce: isOn,
      );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final LavkooPalette palette = LavkooPalette.of(context);
    final PricingPolicyModel policy = widget.policy;

    return Column(children: <Widget>[
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          children: <Widget>[
            LavkooPaneWidget(
              padding: EdgeInsets.zero,
              isClipped: true,
              child: Column(children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        controller: _minPrice,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: MarketMoney.inputFormatters(),
                        style: LavkooType.figure(34, color: palette.text),
                        decoration: writtenOnTheTag(
                            context, 'never_sell_below_this_price'),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _minMargin,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: LavkooType.figure(24, color: palette.text),
                        decoration: writtenOnTheTag(
                            context, 'minimum_margin_over_cost_percent',
                            note:
                                'only_applies_to_products_with_a_recorded_cost'),
                      ),
                    ],
                  ),
                ),
                _Floor(isOn: policy.enforce),
              ]),
            ),
            const SizedBox(height: 18),
            LavkooSwitchFieldWidget(
              title: getTranslated('enforce_this_floor', context)!,
              note: getTranslated(
                  'applies_to_your_own_edits_bulk_changes_and_rules', context),
              value: policy.enforce,
              onChanged: (bool isOn) => _keep(isOn: isOn),
            ),
            if (policy.onButEmpty)
              _warning(context, 'this_floor_is_on_but_has_nothing_in_it'),
            if (policy.marginCoversNothing)
              _warning(context, 'none_of_your_products_have_a_recorded_cost'),
            const SizedBox(height: 22),
            _covered(context),
          ],
        ),
      ),
      LavkooBottomBarWidget(children: <Widget>[
        LavkooBusyButtonWidget(
          isBusy: widget.finance.isSavingPolicy,
          text: getTranslated('save', context)!,
          onPressed: () => _keep(isOn: policy.enforce),
        ),
      ]),
    ]);
  }

  /// How many of the products the margin can speak about.
  Widget _covered(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int known = widget.policy.productsWithACost;
    final int all = widget.policy.productsTotal;
    final String words =
        getTranslated('products_have_a_recorded_cost', context)!;

    return Row(children: <Widget>[
      LavkooRingWidget(
        size: 84,
        part: all == 0 ? 0 : known / all,
        spoken: '$known / $all $words',
        isOfConcern: known == 0,
        child: LavkooFigureText(known.grouped, size: 24, color: palette.text),
      ),
      const SizedBox(width: 18),
      Expanded(
        child: Text(
          '${lavkooApart('$known / $all')} $words',
          style: LavkooType.label
              .copyWith(fontSize: 15, height: 1.45, color: palette.text),
        ),
      ),
    ]);
  }

  Widget _warning(BuildContext context, String key) => LavkooNoticeWidget(
        icon: Icons.warning_amber_rounded,
        margin: const EdgeInsets.only(top: 12),
        color: LavkooPalette.of(context).warning,
        child: Text(getTranslated(key, context) ?? ''),
      );
}

/// Below the line no price is taken: hatched and firm while the floor is on, only drawn while it is off.
class _Floor extends StatelessWidget {
  const _Floor({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: isOn ? 1 : 0),
      duration: LavkooMotion.of(context).duration,
      curve: LavkooMotion.curve,
      builder: (BuildContext context, double firm, Widget? words) =>
          CustomPaint(
        painter: _FloorPainter(
            firm: firm, line: palette.accent, ground: palette.border),
        child: words,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Row(spacing: 10, children: <Widget>[
          Icon(isOn ? Icons.lock_outline_rounded : Icons.lock_open_rounded,
              size: 20, color: palette.secondText),
          Expanded(
            child: Text(
                getTranslated(
                    'a_price_below_this_is_refused_before_it_is_saved',
                    context)!,
                style: LavkooType.note.copyWith(color: palette.secondText)),
          ),
        ]),
      ),
    );
  }
}

class _FloorPainter extends CustomPainter {
  const _FloorPainter(
      {required this.firm, required this.line, required this.ground});

  final double firm;
  final Color line;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    if (firm > 0) {
      canvas.drawRect(
          box,
          LavkooTexture.hatch(ground.withValues(alpha: ground.a * firm),
              line: 2, step: 10));
    }
    final Paint edge = Paint()
      ..color = line
      ..strokeWidth = 1 + 2 * firm;
    if (firm > .98) {
      canvas.drawLine(Offset.zero, Offset(size.width, 0), edge);
      return;
    }
    for (double x = 0; x < size.width; x += 12) {
      canvas.drawLine(Offset(x, 0), Offset(x + 6 + 6 * firm, 0), edge);
    }
  }

  @override
  bool shouldRepaint(_FloorPainter old) =>
      old.firm != firm || old.line != line || old.ground != ground;
}
