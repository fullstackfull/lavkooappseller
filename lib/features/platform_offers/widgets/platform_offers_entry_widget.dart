import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_screen.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Leads from the coupons to the platform's offers, with how many wait for an answer. Nothing while the platform offers none.
class PlatformOffersEntryWidget extends StatelessWidget {
  const PlatformOffersEntryWidget({super.key, required this.controller});

  final PlatformOffersController controller;

  @override
  Widget build(BuildContext context) {
    final GetIt locator = GetIt.instance;
    final SellerPermissionController? permissions =
        locator.isRegistered<SellerPermissionController>()
            ? locator<SellerPermissionController>()
            : null;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[controller, permissions]),
      builder: (BuildContext context, _) {
        final bool mayAnswer =
            permissions?.scope.allows(SellerScreen.platformOffers) ?? true;
        if (!controller.isOffered || !mayAnswer) return const SizedBox.shrink();

        final int waiting = controller.offers?.waiting ?? 0;

        return LavkooRowsWidget(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            children: <Widget>[
              LavkooRowWidget(
                icon: Icons.handshake_outlined,
                title: getTranslated('offers_of_the_platform', context) ?? '',
                note: getTranslated(
                    waiting == 0
                        ? 'no_offer_waits_for_your_answer'
                        : 'waiting_for_your_answer',
                    context),
                trailing: waiting == 0
                    ? null
                    : Text('$waiting',
                        style: robotoBold.copyWith(
                            fontSize: 18,
                            color: LavkooPalette.of(context).primary)),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) =>
                            PlatformOffersScreen(controller: controller))),
              ),
            ]);
      },
    );
  }
}
