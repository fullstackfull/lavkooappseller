import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Asks a question with two answers. True only for yes.
Future<bool> askThePlatformOperator(BuildContext context,
        {required String title, required String question}) async =>
    await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => CustomConfirmationDialogWidget(
        title: title,
        description: question,
        yesButtonText: getTranslated('confirm', dialogContext)!,
        noButtonText: getTranslated('cancel', dialogContext)!,
        onYesPressed: () => Navigator.pop(dialogContext, true),
      ),
    ) ??
    false;

/// Every write of the daily management goes through here: what is about to change is said and agreed to, the write is
/// sent, and where the server wants the second factor again it is asked for and the same write is sent once more.
///
/// A refusal is left in [PlatformAdminPartController.refusal], for the page the write was made from to say.
Future<bool> carryOutPlatformAct(
  BuildContext context, {
  required PlatformAdminPartController part,
  required String title,
  required String question,
  required Future<bool> Function() act,
  required String done,
}) async {
  final bool isAgreed =
      await askThePlatformOperator(context, title: title, question: question);
  if (!isAgreed || !context.mounted) return false;

  bool isDone = await act();
  if (!context.mounted) return isDone;

  if (!isDone &&
      part.refusal?.kind == PlatformAdminFailureKind.stepUpRequired) {
    final bool isProved =
        await showPlatformStepUpDialog(context, part.session) ?? false;
    if (!isProved || !context.mounted) return false;

    isDone = await act();
    if (!context.mounted) return isDone;
  }
  if (isDone) showCustomSnackBarWidget(done, context, isError: false);

  return isDone;
}
