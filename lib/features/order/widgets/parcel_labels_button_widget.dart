import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_export_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// The papers of 10 by 15 centimetres that are stuck on the parcels of [orders], one for each that still has to be carried.
/// Nothing stands here where none has.
class ParcelLabelsButtonWidget extends StatelessWidget {
  const ParcelLabelsButtonWidget({super.key, required this.orders});

  final List<Order> orders;

  static const Set<String> _waits = <String>{'confirmed', 'processing'};

  /// As many as the server prints at once.
  static const int _most = 100;

  static bool waitsForACarrier(Order order) =>
      _waits.contains(order.orderStatus) && order.orderType != 'POS';

  @override
  Widget build(BuildContext context) {
    final List<int> waiting = <int>[
      for (final Order order in orders)
        if (order.id case final int id when waitsForACarrier(order)) id,
    ].take(_most).toList();
    final bool? isBusy = context
        .select<ReportController?, bool?>((reports) => reports?.isExporting);
    if (waiting.isEmpty || isBusy == null) return const SizedBox.shrink();

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: LavkooChipWidget(
        icon: isBusy ? Icons.hourglass_top_rounded : Icons.print_outlined,
        label: getTranslated(
            waiting.length == 1 ? 'print_the_label' : 'print_the_labels',
            context)!,
        count: waiting.length == 1 ? null : waiting.length,
        isChosen: null,
        onTap: () {
          if (!isBusy) _print(context, waiting);
        },
      ),
    );
  }

  void _print(BuildContext context, List<int> waiting) =>
      ReportExportButtonWidget.download(
        context,
        ReportExportOption(
          uri: AppConstants.parcelLabels,
          fileName: 'shipping-labels.pdf',
          label: 'print_the_labels',
          icon: Icons.print_outlined,
          queryParameters: <String, dynamic>{'order_ids[]': waiting},
        ),
      );
}
