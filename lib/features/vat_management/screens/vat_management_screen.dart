import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/vat_management/screens/vat_report_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class VatManagementScreen extends StatelessWidget {
  const VatManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('reports', context)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        LavkooRowsWidget(children: [
          LavkooRowWidget(
            icon: Icons.percent_rounded,
            title: getTranslated('vat_report', context)!,
            note: getTranslated('see_vat_collected_and_applied_on_transactions', context),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VatReportScreen())),
          ),
        ]).animateSectionEntrance(index: 0),
      ]),
    );
  }
}
