import 'package:get_it/get_it.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_seal_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_screen.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The letter-box of the shop over its coupons: an envelope of the platform with the number of offers that wait pressed into its seal.
/// Nothing while the platform offers none.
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

        return _letter(context, controller.offers?.waiting ?? 0);
      },
    );
  }

  Widget _letter(BuildContext context, int waiting) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaperWidget(
      corner: LavkooShape.inner,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => PlatformOffersScreen(controller: controller))),
      child: Row(spacing: 16, children: <Widget>[
        _Envelope(waiting: waiting),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(getTranslated('offers_of_the_platform', context) ?? '',
                    style:
                        LavkooType.words(15.5, FontWeight.w700, palette.text)),
                Text(
                    getTranslated(
                            waiting == 0
                                ? 'no_offer_waits_for_your_answer'
                                : 'waiting_for_your_answer',
                            context) ??
                        '',
                    style: LavkooType.note.copyWith(
                        color: waiting == 0
                            ? palette.mutedText
                            : palette.warning)),
              ]),
        ),
        Icon(Icons.arrow_forward_rounded, size: 20, color: palette.mutedText),
      ]),
    );
  }
}

/// Closed with a seal while something waits, and open once everything was answered.
class _Envelope extends StatelessWidget {
  const _Envelope({required this.waiting});

  final int waiting;

  static const Size _size = Size(74, 52);
  static const double _flap = 24;
  static const double _seal = 34;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      width: _size.width,
      height: _size.height,
      decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: palette.strongBorder)),
      child: CustomPaint(
        painter: LavkooFlap(
            fill: palette.fill,
            line: palette.strongBorder,
            depth: _flap,
            corner: 7),
        child: Align(
          alignment: const Alignment(0, .1),
          child: waiting == 0
              ? null
              : LavkooSealWidget(
                  wax: palette.accent, size: _seal, child: Text('$waiting')),
        ),
      ),
    );
  }
}
