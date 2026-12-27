import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_details_dialog_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/add_new_coupon_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_card_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/platform_coupons_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offers_entry_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';



class CouponListScreen extends StatefulWidget {
  /// The platform's offers to the shop; those of the app when none are given.
  final PlatformOffersController? platformOffers;

  const CouponListScreen({super.key, this.platformOffers});
  @override
  State<CouponListScreen> createState() => _CouponListScreenState();
}

class _CouponListScreenState extends State<CouponListScreen> {

  ScrollController scrollController = ScrollController();
  late final PlatformOffersController? _platformOffers = widget.platformOffers ??
      (GetIt.instance.isRegistered<PlatformOffersController>() ? GetIt.instance<PlatformOffersController>() : null);

  @override
  void initState() {
    Provider.of<CouponController>(context, listen: false).getCouponList(context,1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _platformOffers?.load());
    super.initState();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _add() => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddNewCouponScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('coupon_list', context)),
      body: Column(children: [
        if (_platformOffers != null) PlatformOffersEntryWidget(controller: _platformOffers),
        Expanded(
          child: Consumer<CouponController>(
            builder: (context, couponProvider, _) {
              if (couponProvider.couponModel == null) {
                return LavkooUnreadWidget(
                  why: couponProvider.whyNotRead(),
                  again: () => couponProvider.getCouponList(context, 1),
                  waiting: const LavkooBonesWidget(height: 150, count: 5),
                );
              }

              final List<Coupons> own = couponProvider.couponModel!.coupons ?? [];
              final List<Coupons> platformCoupons = couponProvider.couponModel!.platformCoupons ?? [];

              if (own.isEmpty && platformCoupons.isEmpty) return const NoDataScreen(title: 'no_coupons_yet', scene: LavkooScene.ticket);

              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(children: [
                  PaginatedListViewWidget(
                    reverse: false,
                    scrollController: scrollController,
                    totalSize: couponProvider.couponModel!.totalSize,
                    offset: couponProvider.couponModel != null ? int.parse(couponProvider.couponModel!.offset!) : null,
                    onPaginate: (int? offset) async {
                      await couponProvider.getCouponList(context, offset!, reload: false);
                    },
                    itemView: Column(children: [
                      for (final (int index, Coupons coupon) in own.indexed)
                        CouponCardWidget(
                          coupons: coupon,
                          index: index,
                          onTap: () => showLavkooSheet<void>(context, (_) => CouponDetailsDialogWidget(coupons: coupon)),
                        ),
                    ]),
                  ),
                  if (platformCoupons.isNotEmpty) PlatformCouponsWidget(coupons: platformCoupons, platformOffers: _platformOffers),
                ]),
              );
            },
          ),
        ),
        LavkooBottomBarWidget(children: [
          FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded, size: 21), label: Text(getTranslated('add_a_coupon', context)!)),
        ]),
      ]),
    );
  }
}
