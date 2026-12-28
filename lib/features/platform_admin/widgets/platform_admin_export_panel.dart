import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_file_leaf_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What becomes of the file the server streamed. Overridden only by a test: a
/// widget test has no share sheet, as it has no phone to register for alerts.
typedef PlatformExportHandOff = Future<void> Function(PlatformExportFile file);

/// ONE market's orders taken off the platform, as the file the server streams.
///
/// It sits under the orders list, of the same market and the same window, and is
/// drawn only for a grant that holds `export` -- a capability the server gives
/// on purpose and never by default -- and only while one market is in view: a
/// file holds one named market, and with every market in view the list above it
/// already says which choice it needs.
///
/// **Nothing of the file is held here.** It arrives in a local variable, the
/// panel says how many rows were in it, and it goes to the share sheet. What is
/// in it is the server's to decide: the app reads only the watermark, which
/// names the person who asked for it, and no customer is in it at all.
///
/// **And nothing of it is written to disk by this feature.** The bytes are
/// handed to the system share sheet, which is where the reader chooses what
/// becomes of them -- saved to Files, sent to an accountant, opened in a
/// spreadsheet. To hand the sheet something to read, the share plugin writes a
/// file of its own under the operating system's temporary directory; that copy
/// is the platform's, in the plugin's own code, and the system reclaims it. No
/// path, no directory and no copy of the rows is in this feature's source, which
/// `platform_admin_source_rules_test` holds it to. That is the honest shape of
/// it: the shell keeps nothing, and a transient copy exists outside the shell.
class PlatformAdminExportPanel extends StatelessWidget {
  final PlatformAdminController controller;

  /// What becomes of the file, where something other than the share sheet is to
  /// become of it. Null is the share sheet, which is what ships.
  final PlatformExportHandOff? handOff;

  const PlatformAdminExportPanel({
    super.key,
    required this.controller,
    this.handOff,
  });

  @override
  Widget build(BuildContext context) {
    if (!controller.can(PlatformCapability.export) ||
        controller.ordersNeedOneMarket) {
      return const SizedBox.shrink();
    }

    final PlatformAdminFailure? failure = controller.exportFailure;

    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(children: <Widget>[
              const LavkooFileLeafWidget(name: '.csv'),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                    getTranslated('platform_admin_export_orders', context)!,
                    style:
                        LavkooType.words(17, FontWeight.w800, palette.text)),
              ),
              const SizedBox(width: 10),
              TextButton.icon(
                style: platformActionStyle(context),
                onPressed:
                    controller.isExporting ? null : () => _export(context),
                icon: controller.isExporting
                    ? const LavkooBusyMarkWidget()
                    : const Icon(Icons.file_download_outlined, size: 20),
                label: Text(getTranslated('export', context)!),
              ),
            ]),
            const SizedBox(height: 10),
            Text(getTranslated('platform_admin_export_watermark_note', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.secondText)),
            if (failure != null) ...<Widget>[
              const SizedBox(height: 12),
              PlatformAdminFailureBanner(failure: failure),
            ],
          ]),
    );
  }

  Future<void> _export(BuildContext context) async {
    final PlatformExportFile? file = await controller.exportOrders();
    if (!context.mounted) return;

    if (file != null) {
      await _handOn(context, file);
      return;
    }

    // The one refusal this panel can clear itself: the token is good and so is
    // the grant, and what the server wants is the second factor proved again.
    // Every other refusal is already drawn above the button, and saying it a
    // second time as a message that goes away would read as a second thing
    // having gone wrong.
    if (!controller.exportNeedsStepUp) return;

    final bool proved =
        await showPlatformStepUpDialog(context, controller) ?? false;
    if (!proved || !context.mounted) return;

    final PlatformExportFile? afterTheProof = await controller.exportOrders();
    if (afterTheProof == null || !context.mounted) return;

    await _handOn(context, afterTheProof);
  }

  /// Says what is in the file, and then hands it on.
  ///
  /// In that order, and the sentence makes no claim about what the reader then
  /// chose: a share sheet that is opened and dismissed answers the same as one
  /// that is used, and "the file was sent" would be a guess. A market that sold
  /// nothing in the window answers a file of its watermark and its header row,
  /// which is not a failure and must not read as one -- but a reader who is not
  /// told would take an empty spreadsheet for a broken export.
  Future<void> _handOn(BuildContext context, PlatformExportFile file) async {
    final int rows = file.rowCount;
    showCustomSnackBarWidget(
      rows == 0
          ? getTranslated('platform_admin_export_empty', context)
          : '${getTranslated('platform_admin_export_rows', context)!}: $rows',
      context,
      sanckBarType: rows == 0 ? SnackBarType.warning : SnackBarType.success,
    );

    await (handOff ?? _toTheShareSheet)(file);
  }
}

/// Hands the bytes to the system share sheet.
///
/// `XFile.fromData` carries no path, which is what has the plugin write the
/// temporary copy itself rather than this feature naming a directory. The name
/// goes in `fileNameOverrides` because `cross_file` ignores `XFile.name` on both
/// phones; it is the name the SERVER gave in `Content-Disposition`, which the API
/// client has already refused to read as anything holding a path separator, and
/// where the server gave none nothing is sent and the plugin names the file after
/// its type. The app never invents one: a name of the app's own would say the
/// window the app asked about and not the window the server exported.
Future<void> _toTheShareSheet(PlatformExportFile file) async {
  final String? name = file.name;

  await SharePlus.instance.share(ShareParams(
    files: <XFile>[
      XFile.fromData(utf8.encode(file.text), mimeType: 'text/csv'),
    ],
    fileNameOverrides: name == null ? null : <String>[name],
  ));
}
