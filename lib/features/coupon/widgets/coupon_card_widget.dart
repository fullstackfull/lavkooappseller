import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_life_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_life.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/add_new_coupon_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_code_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_worth_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A coupon as it is handed out: what it takes off shines while the coupon works, its days are a thread,
/// its code is copied at a touch. The shop's own is switched and changed here, the platform's is read.
class CouponCardWidget extends StatelessWidget {
  const CouponCardWidget({super.key, required this.coupon, this.index, this.note, this.typed, this.onTap, this.isDraft = false});

  final Coupons coupon;
  final int? index;

  /// Said beneath it, such as who pays for a coupon of the platform.
  final String? note;

  /// The figure as it stands in the form.
  final String? typed;
  final VoidCallback? onTap;

  /// Whether the coupon is only being written: it is then neither switched nor changed nor copied.
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final CouponLife life = CouponLife.of(coupon);
    final bool isOver = life == CouponLife.over;
    final bool works = life == CouponLife.running && (coupon.status == 1 || isDraft);

    return LavkooTicketWidget(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 12),
      stub: 104,
      isLit: works,
      isSpent: isOver,
      worth: CouponWorthWidget(coupon: coupon, typed: typed, isOnNight: works, isQuiet: isOver),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        _Head(coupon: coupon, life: life, isDraft: isDraft),
        const SizedBox(height: 8),
        LavkooLifeWidget(from: DayNames.dateOnly(coupon.startDate), to: DayNames.dateOnly(coupon.expireDate), isQuiet: !works),
        if (!isDraft) ...<Widget>[
          const SizedBox(height: 12),
          _Foot(coupon: coupon, index: index),
        ],
        if (note != null) Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(note!, style: LavkooType.note.copyWith(color: LavkooPalette.of(context).secondText)),
        ),
      ]),
    );
  }
}

/// Whether the platform added [coupon], which the shop then only reads.
bool _isOfThePlatform(BuildContext context, Coupons coupon) =>
    !coupon.mayBeChangedBy(Provider.of<ProfileController>(context, listen: false).userId);

void _sayItIsThePlatforms(BuildContext context) =>
    showCustomSnackBarWidget(getTranslated('coupon_tooltip', context), context, sanckBarType: SnackBarType.warning);

/// Its name, whether it can be used today and how often it was.
class _Head extends StatelessWidget {
  const _Head({required this.coupon, required this.life, required this.isDraft});

  final Coupons coupon;
  final CouponLife life;
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String title = (coupon.title ?? '').trim();
    final bool hasMenu = !isDraft && coupon.mayChange != false;

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: Padding(
          padding: EdgeInsets.only(top: hasMenu ? 8 : 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(title.isEmpty ? getTranslated('coupon_title', context)! : title,
                maxLines: LavkooLetters.areLarge(context) ? 4 : 2,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.words(15, FontWeight.w800, title.isEmpty ? palette.mutedText : palette.text)),
            if (life != CouponLife.running)
              Text(getTranslated(life.word, context)!, style: LavkooType.note.copyWith(color: palette.warning))
            else if (coupon.orderCount != null && !isDraft)
              Text('${getTranslated('times_used', context)}: ${coupon.orderCount}', style: LavkooType.note.copyWith(color: palette.mutedText)),
          ]),
        ),
      ),
      if (hasMenu) CouponMenuWidget(coupon: coupon),
    ]);
  }
}

/// Its code, and the switch that hands it out or holds it back.
class _Foot extends StatelessWidget {
  const _Foot({required this.coupon, required this.index});

  final Coupons coupon;
  final int? index;

  @override
  Widget build(BuildContext context) {
    final Widget code = CouponCodeWidget(code: coupon.code ?? '');
    final Widget? onOff = coupon.mayChange == false ? null : _switch(context);
    if (LavkooLetters.areLarge(context)) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: <Widget>[code, if (onOff != null) onOff]);
    }

    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, spacing: 8, children: <Widget>[
      Flexible(child: code),
      if (onOff != null) onOff,
    ]);
  }

  Widget _switch(BuildContext context) => Semantics(
          label: '${getTranslated('statuss', context)}: ${getTranslated(coupon.status == 1 ? 'active' : 'inactive', context)}',
          child: LavkooSwitchWidget(
            isOn: coupon.status == 1,
            onTurn: (bool isActive) => _isOfThePlatform(context, coupon)
                ? _sayItIsThePlatforms(context)
                : Provider.of<CouponController>(context, listen: false).updateCouponStatus(context, coupon.id, isActive ? 1 : 0, index),
          ),
        );
}

/// What can be done with a coupon of the shop; one of the platform says why it cannot.
class CouponMenuWidget extends StatelessWidget {
  const CouponMenuWidget({super.key, required this.coupon});

  final Coupons coupon;

  Future<void> _delete() async {
    showDialog<void>(context: Get.context!, builder: (_) => Center(child: LavkooRingsWidget(label: getTranslated('loading', Get.context!))));
    await Provider.of<CouponController>(Get.context!, listen: false).deleteCoupon(Get.context!, coupon.id);
    Navigator.of(Get.context!).pop();
  }

  void _act(BuildContext context, String action) {
    if (_isOfThePlatform(context, coupon)) {
      _sayItIsThePlatforms(context);
    } else if (action == 'delete') {
      LavkooAskWidget.show(context,
          title: coupon.title ?? '',
          note: getTranslated('are_you_sure_you_want', context)!,
          action: getTranslated('delete', context)!,
          onYes: _delete);
    } else {
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => AddNewCouponScreen(coupons: coupon)));
    }
  }

  @override
  Widget build(BuildContext context) => LavkooMoreWidget(
        isRefused: _isOfThePlatform(context, coupon),
        actions: <LavkooAction>[
          LavkooAction(icon: Icons.edit_outlined, name: getTranslated('edit', context)!, onTap: () => _act(context, 'edit')),
          LavkooAction(
              icon: Icons.delete_outline_rounded,
              name: getTranslated('delete', context)!,
              isDanger: true,
              onTap: () => _act(context, 'delete')),
        ],
      );
}
