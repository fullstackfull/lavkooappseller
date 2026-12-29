import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_waiting_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_details_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_list_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_team_widget.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/screens/emergency_contact_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The page of those who deliver: the team on the road, what waits for an answer, and the ways to the
/// rest.
class DeliveryManSetupScreen extends StatefulWidget {
  const DeliveryManSetupScreen({super.key});

  @override
  State<DeliveryManSetupScreen> createState() => _DeliveryManSetupScreenState();
}

class _DeliveryManSetupScreenState extends State<DeliveryManSetupScreen> {
  late final DeliveryManController _riders =
      context.read<DeliveryManController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _read());
  }

  Future<void> _read() async {
    if (!mounted) return;
    await Future.wait(<Future<void>>[
      _riders.deliveryManListURI(1, '', isUpdate: true),
      _riders.countWithdrawsThatWait(),
    ]);
  }

  /// What was changed on the page behind is read again on the way back.
  Future<void> _open(Widget page) async {
    await Navigator.push(
        context, MaterialPageRoute<void>(builder: (_) => page));
    await _read();
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final int waiting = riders.withdrawsThatWait ?? 0;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('delivery_man_setup', context)),
      body: RefreshIndicator(
        onRefresh: _read,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            _team(context, riders).animateSectionEntrance(index: 0),
            if (waiting > 0)
              LavkooWaitingWidget(
                margin: const EdgeInsets.only(top: 14),
                figure: waiting.grouped,
                words: getTranslated(
                    waiting == 1 ? 'one_withdraw_waits' : 'withdraws_wait',
                    context)!,
                onTap: () => _open(const DeliveryManWithdrawScreen()),
              ).animateSectionEntrance(index: 1),
            const SizedBox(height: 22),
            _ways(context).animateSectionEntrance(index: 2),
          ],
        ),
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        FilledButton.icon(
          onPressed: () => _open(const AddNewDeliveryManScreen()),
          icon: const Icon(Icons.person_add_alt_rounded, size: 20),
          label: Text(getTranslated('add_new_delivery_man', context)!),
        ),
      ]),
    );
  }

  Widget _team(BuildContext context, DeliveryManController riders) {
    final List<DeliveryMan>? listed = riders.listOfDeliveryMan;
    if (listed == null) {
      return LavkooUnreadWidget(
        why: riders.whyNotRead('riders'),
        again: _read,
        waiting: const LavkooBonesWidget(
            of: LavkooBones.stage, height: 232, count: 1, padding: EdgeInsets.zero),
      );
    }
    if (listed.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.van,
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
        title: getTranslated('no_deliveryman_found', context)!,
        note: getTranslated('no_deliveryman_found_note', context),
      );
    }

    return DeliveryTeamWidget(
      riders: listed,
      inAll: riders.ridersInAll,
      onOpen: (DeliveryMan rider) =>
          _open(DeliveryManDetailsScreen(deliveryMan: rider)),
      onAll: () => _open(const DeliveryManListScreen()),
    );
  }

  Widget _ways(BuildContext context) => LavkooRowsWidget(
        margin: EdgeInsets.zero,
        children: <Widget>[
          LavkooRowWidget(
            title: getTranslated('delivery_man_list', context)!,
            icon: Icons.groups_2_outlined,
            note: getTranslated('delivery_man_list_note', context),
            onTap: () => _open(const DeliveryManListScreen()),
          ),
          LavkooRowWidget(
            title: getTranslated('delivery_withdraws', context)!,
            icon: Icons.payments_outlined,
            note: getTranslated('delivery_withdraws_note', context),
            onTap: () => _open(const DeliveryManWithdrawScreen()),
          ),
          LavkooRowWidget(
            title: getTranslated('emergency_contact_list', context)!,
            icon: Icons.emergency_outlined,
            note: getTranslated('emergency_contact_list_note', context),
            onTap: () => _open(const EmergencyContactScreen()),
          ),
        ],
      );
}
