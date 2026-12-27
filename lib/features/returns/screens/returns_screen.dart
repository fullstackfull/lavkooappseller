import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/return_details_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

/// The goods coming back to this shop.
///
/// A refund used to move money and leave the units unaccounted for. This is
/// where they are followed: authorised, on their way, arrived — restocked or
/// not — or refused.
class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<ReturnController>(context, listen: false).getReturns(clearStatus: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('returns', context)),
      body: Consumer<ReturnController>(
        builder: (context, returns, _) {
          final List<ReturnShipmentModel> shipments = returns.returns;

          return Column(children: [
            if (returns.statuses.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 12),
                child: LavkooChoicesWidget<String?>(
                  choices: {
                    null: getTranslated('all', context) ?? '',
                    for (final String status in returns.statuses) status: getTranslated('return_status_$status', context) ?? status,
                  },
                  chosen: returns.status,
                  onChosen: (String? status) => status == null
                      ? returns.getReturns(clearStatus: true)
                      : returns.getReturns(status: status),
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => returns.getReturns(),
                child: shipments.isEmpty
                    ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                        if (returns.isLoading)
                          const LavkooBonesWidget(height: 104, count: 6, padding: EdgeInsets.symmetric(horizontal: 16))
                        else if (returns.whyNotRead() != null)
                          LavkooUnreadWidget(why: returns.whyNotRead(), again: returns.getReturns)
                        else
                          const Padding(
                            padding: EdgeInsets.only(top: 60),
                            child: NoDataScreen(title: 'no_returns_yet', scene: LavkooScene.parcel, padding: EdgeInsets.zero),
                          ),
                      ])
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: shipments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) => ReturnCardWidget(
                          shipment: shipments[index],
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ReturnDetailsScreen(returnId: shipments[index].id),
                          )),
                        ),
                      ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
