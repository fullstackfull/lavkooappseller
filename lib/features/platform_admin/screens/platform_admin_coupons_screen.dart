import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_coupons_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_coupon_form_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_coupon_ticket.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_switch_widgets.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The platform's coupons of one market, on and off (F-048). A coupon that names a shop or a customer is switched here
/// and changed on the web. An order that used a coupon keeps the discount it was given.
class PlatformAdminCouponsScreen extends StatefulWidget {
  final PlatformAdminCouponsController part;

  const PlatformAdminCouponsScreen({super.key, required this.part});

  @override
  State<PlatformAdminCouponsScreen> createState() =>
      _PlatformAdminCouponsScreenState();
}

class _PlatformAdminCouponsScreenState
    extends State<PlatformAdminCouponsScreen> {
  int? _edited;

  PlatformAdminCouponsController get _part => widget.part;

  void _edit(int? couponId) {
    _part.forgetRefusal();
    setState(() => _edited = couponId);
  }

  Future<void> _readAgain() async {
    await _part.readAgain();
    if (mounted) setState(() => _edited = null);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          final int? edited = _edited;
          final PlatformCoupon? coupon = edited == null || _part.needsOneMarket
              ? null
              : _part.couponOf(edited);

          return coupon == null
              ? _list(context)
              : PlatformCouponFormPage(
                  key: ValueKey<int>(coupon.id),
                  part: _part,
                  market: _part.session.market,
                  seen: coupon,
                  onSave: (PlatformNewCoupon form) =>
                      _part.change(coupon, form),
                  onReadAgain: _readAgain,
                  onBack: () => _edit(null),
                );
        },
      );

  Widget _list(BuildContext context) => PlatformManagedListView<PlatformCoupon>(
        part: _part,
        held: _part.coupons,
        onLoad: _part.load,
        onLoadMore: _part.loadMore,
        chooseOneMarket:
            getTranslated('platform_admin_coupons_one_market', context)!,
        nothingHere: getTranslated('platform_admin_no_coupons', context)!,
        onReadAgain: _part.readAgain,
        emptyScene: LavkooScene.ticket,
        above: <Widget>[
          PlatformChipRow<String?>(
            selected: _part.state,
            options: <PlatformChipOption<String?>>[
              PlatformChipOption<String?>(
                  value: null, label: getTranslated('all', context)!),
              for (final bool isOn in const <bool>[true, false])
                PlatformChipOption<String?>(
                  value: isOn
                      ? PlatformSwitchable.active
                      : PlatformSwitchable.draft,
                  label: PlatformAdminTexts.onOrOff(context, isOn: isOn),
                ),
            ],
            onSelected: (String? state) => _part.show(state: state),
          ),
          const SizedBox(height: 12),
        ],
        tileOf: (PlatformCoupon coupon) => _tile(context, coupon),
      );

  Widget _tile(BuildContext context, PlatformCoupon coupon) {
    return PlatformCouponTicket(
      title: coupon.title,
      code: coupon.code,
      worth: coupon.isPercentage
          ? AmountInWords.percent(coupon.discount.replaceFirst(RegExp(r'\.0+$'), ''), language: AmountInWords.languageOf(context))
          : PlatformAdminTexts.money(coupon.discount, coupon.currency, language: AmountInWords.languageOf(context)),
      isOn: coupon.isOn,
      from: DateTime.tryParse(coupon.startDate),
      until: DateTime.tryParse(coupon.expireDate),
      facts: <String>[
        '${getTranslated('minimum_purchase', context)}: ${lavkooTogether(PlatformAdminTexts.money(coupon.minPurchase, coupon.currency, language: AmountInWords.languageOf(context)))}',
        if (!coupon.mayChange)
          PlatformAdminTexts.notPossible(
              context, 'coupon_is_changed_on_the_web'),
      ],
      below: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
            if (_part.may(PlatformCapability.couponSwitch))
              PlatformSwitchButton(
                part: _part,
                row: coupon,
                questionOn: getTranslated(
                    'platform_admin_coupon_on_question', context)!,
                questionOff: getTranslated(
                    'platform_admin_coupon_off_question', context)!,
                onSwitch: () => _part.switchIt(coupon),
              ),
            if (coupon.mayChange && _part.may(PlatformCapability.couponChanges))
              TextButton.icon(
                style: platformActionStyle(context),
                onPressed: _part.isWriting ? null : () => _edit(coupon.id),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(getTranslated('edit', context)!),
              ),
          ]),
        ),
      ],
    );
  }
}
