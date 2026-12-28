import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/top_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/riders_podium_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/top_delivery_man_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Who delivered the most: three on the podium, and on their own page everybody after them.
class TopDeliveryManViewWidget extends StatelessWidget {
  const TopDeliveryManViewWidget({super.key, this.isMain = false});

  /// Whether it is a part of the first page of the shop, which shows the podium alone.
  final bool isMain;

  static const int _onThePodium = 3;

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final List<DeliveryMan>? best = riders.topDeliveryManList;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, isMain ? 0 : 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (isMain)
            LavkooSectionTitleWidget(
              title: getTranslated('top_delivery_man', context)!,
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
              onViewAll: (best?.length ?? 0) > _onThePodium
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => const TopDeliveryMAnScreen()))
                  : null,
            ),
          if (best?.isNotEmpty ?? false) ...<Widget>[
            _podium(context, best!),
            if (!isMain) ..._after(context, best),
          ] else if (best != null && riders.isLoading)
            const LavkooBonesWidget(
                of: LavkooBones.stage,
                height: 260,
                count: 1,
                padding: EdgeInsets.zero)
          else if (best != null)
            LavkooUnreadWidget(
              why: riders.whyNotRead('best'),
              again: () => riders.getTopDeliveryManList(context),
              waiting: LavkooEmptyWidget(
                scene: LavkooScene.van,
                sceneSize: isMain ? 120 : 156,
                title: getTranslated('no_deliveryman_found', context)!,
              ),
            ),
        ],
      ),
    );
  }

  Widget _podium(BuildContext context, List<DeliveryMan> best) =>
      LavkooStageWidget(
        margin: EdgeInsets.zero,
        litBy: best.first.id,
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: RidersPodiumWidget(riders: best),
      );

  List<Widget> _after(BuildContext context, List<DeliveryMan> best) => <Widget>[
        const SizedBox(height: 12),
        for (final (int at, DeliveryMan rider)
            in best.indexed.skip(_onThePodium)) ...<Widget>[
          if (at > _onThePodium) const LavkooDottedLineWidget(height: 1),
          TopDeliveryManWidget(deliveryMan: rider, place: at + 1)
              .animateListEntrance(at - _onThePodium),
        ],
      ];
}
