import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart' show OpenFile;
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One export the current report can be downloaded as.
class ReportExportOption {
  final String uri;
  final String fileName;
  final String label;
  final IconData icon;
  final Map<String, dynamic>? queryParameters;

  const ReportExportOption({
    required this.uri,
    required this.fileName,
    required this.label,
    required this.icon,
    this.queryParameters,
  });
}

/// The download control on a report page.
///
/// The file is rendered by the same exporters the vendor panel uses, so what a
/// seller downloads from their phone is the document their accountant already
/// knows. Saving it is reported either way: a download that silently does
/// nothing is indistinguishable from one that failed.
class ReportExportButtonWidget extends StatelessWidget {
  final List<ReportExportOption> options;
  const ReportExportButtonWidget({super.key, required this.options});

  static Future<void> download(BuildContext context, ReportExportOption option) async {
    final ReportController reports = Provider.of<ReportController>(context, listen: false);

    final String? savedPath = await reports.downloadExport(
      uri: option.uri,
      fileName: option.fileName,
      queryParameters: option.queryParameters,
    );

    if (!context.mounted) {
      return;
    }

    if (savedPath == null) {
      showCustomSnackBarWidget(
        getTranslated('export_failed', context), context, sanckBarType: SnackBarType.error,
      );
      return;
    }

    showCustomSnackBarWidget(
      getTranslated('export_downloaded', context), context, sanckBarType: SnackBarType.success,
    );
    await OpenFile.open(savedPath);
  }

  /// A report that comes in one kind of file is taken at once; of several one is chosen first.
  Future<void> _choose(BuildContext context) async {
    if (options.length == 1) return download(context, options.first);

    final ReportExportOption? chosen = await showLavkooSheet<ReportExportOption>(
      context,
      (BuildContext sheet) => LavkooSheetWidget(
        title: getTranslated('download', sheet)!,
        child: Column(children: <Widget>[
          for (final ReportExportOption option in options)
            LavkooRowWidget(
              icon: option.icon,
              title: getTranslated(option.label, sheet) ?? option.label,
              onTap: () => Navigator.pop(sheet, option),
            ),
        ]),
      ),
    );
    if (chosen != null && context.mounted) await download(context, chosen);
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ReportController, bool>(
      selector: (_, ReportController reports) => reports.isExporting,
      builder: (BuildContext context, bool isExporting, _) => isExporting
          ? const SizedBox.square(dimension: 46, child: Center(child: LavkooRingsWidget(width: 30)))
          : LavkooRoundButtonWidget(
              icon: Icons.download_rounded,
              label: getTranslated(options.length == 1 ? options.first.label : 'download', context)!,
              onTap: () => _choose(context),
            ),
    );
  }
}
