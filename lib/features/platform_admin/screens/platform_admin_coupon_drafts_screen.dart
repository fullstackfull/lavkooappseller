import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_promotions_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_coupon_form_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_coupon_ticket.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The coupons of one market that are switched off, and writing a new one down. The ones that are on, and switching one, are a part of their own.
class PlatformAdminCouponDraftsScreen extends StatefulWidget {
  final PlatformAdminCouponDraftsController part;

  const PlatformAdminCouponDraftsScreen({super.key, required this.part});

  @override
  State<PlatformAdminCouponDraftsScreen> createState() =>
      _PlatformAdminCouponDraftsScreenState();
}

class _PlatformAdminCouponDraftsScreenState
    extends State<PlatformAdminCouponDraftsScreen> {
  bool _isAdding = false;

  PlatformAdminCouponDraftsController get _part => widget.part;

  void _setAdding(bool isAdding) {
    _part.forgetRefusal();
    setState(() => _isAdding = isAdding);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          if (_isAdding && !_part.needsOneMarket) {
            return PlatformCouponFormPage(
              part: _part,
              market: _part.session.market,
              onSave: _part.draft,
              onReadAgain: _part.forgetRefusal,
              onBack: () => _setAdding(false),
            );
          }

          return PlatformManagedListView<PlatformCouponDraft>(
            part: _part,
            held: _part.coupons,
            onLoad: _part.load,
            onLoadMore: _part.loadMore,
            chooseOneMarket: getTranslated(
                'platform_admin_coupon_drafts_one_market', context)!,
            nothingHere:
                getTranslated('platform_admin_no_coupon_drafts', context)!,
            above: <Widget>[
              PlatformAdminNote(
                  text: getTranslated(
                      'platform_admin_coupon_drafts_note', context)!),
              const SizedBox(height: 16),
            ],
            emptyScene: LavkooScene.ticket,
            foot: PlatformFormFoot(
              text: getTranslated('platform_admin_new_coupon', context)!,
              icon: Icons.add_rounded,
              isBusy: false,
              onPressed: () => _setAdding(true),
            ),
            tileOf: (PlatformCouponDraft coupon) => PlatformCouponTicket(
              title: coupon.title,
              code: coupon.code,
              from: DateTime.tryParse(coupon.startDate ?? ''),
              until: DateTime.tryParse(coupon.expireDate ?? ''),
            ),
          );
        },
      );
}
