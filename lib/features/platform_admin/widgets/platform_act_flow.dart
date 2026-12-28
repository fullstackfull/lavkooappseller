import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_question_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks a question with two answers, and where there are [changes] what stands now beside what it becomes. True only for yes.
/// What cannot be taken back is asked for in the colour of what is over.
Future<bool> askThePlatformOperator(BuildContext context,
        {required String title,
        required String question,
        bool isGrave = false,
        List<PlatformChange> changes = const <PlatformChange>[]}) async =>
    await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => LavkooQuestionWidget(
        title: title,
        color: isGrave ? LavkooPalette.of(dialogContext).error : null,
        yes: getTranslated('confirm', dialogContext),
        no: getTranslated('cancel', dialogContext),
        onYes: () => Navigator.pop(dialogContext, true),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(question),
              if (changes.isNotEmpty) ...<Widget>[
                const SizedBox(height: 18),
                PlatformChangesWidget(changes: changes),
              ],
            ]),
      ),
    ) ??
    false;

/// The refusal of the last write, where there is one. It takes one place on a page whether it is there or not, so that
/// what stands below it, words somebody typed among it, is not built anew when it comes.
class PlatformRefusalView extends StatelessWidget {
  const PlatformRefusalView({super.key, required this.part, this.onReadAgain});

  final PlatformAdminPartController part;

  /// Reads what stands now, for a write that met something somebody else changed.
  final VoidCallback? onReadAgain;

  @override
  Widget build(BuildContext context) {
    final PlatformAdminFailure? refusal = part.refusal;
    if (refusal == null) return const SizedBox.shrink();

    final bool isBehind =
        refusal.kind == PlatformAdminFailureKind.changedMeanwhile &&
            onReadAgain != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PlatformAdminFailureBanner(failure: refusal),
            if (isBehind) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                  getTranslated(
                      'platform_admin_changed_meanwhile_hint', context)!,
                  style: LavkooType.note.copyWith(
                      height: 1.5, color: LavkooPalette.of(context).mutedText)),
              const SizedBox(height: 8),
              TextButton.icon(
                style: platformActionStyle(context),
                onPressed: onReadAgain,
                icon: const Icon(Icons.refresh_rounded),
                label:
                    Text(getTranslated('platform_admin_read_again', context)!),
              ),
            ],
          ]),
    );
  }
}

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
  List<PlatformChange> changes = const <PlatformChange>[],
}) async {
  // The row the act was asked from is drawn anew when a refusal appears above it, so what follows stands on the navigator.
  final BuildContext standing = Navigator.of(context).context;
  final bool isAgreed = await askThePlatformOperator(context,
      title: title, question: question, changes: changes);
  if (!isAgreed || !standing.mounted) return false;

  bool isDone = await act();
  if (!standing.mounted) return isDone;

  if (!isDone &&
      part.refusal?.kind == PlatformAdminFailureKind.stepUpRequired) {
    final bool isProved =
        await showPlatformStepUpDialog(standing, part.session, act: title) ??
            false;
    if (!isProved || !standing.mounted) return false;

    isDone = await act();
    if (!standing.mounted) return isDone;
  }
  if (isDone) showCustomSnackBarWidget(done, standing, isError: false);

  return isDone;
}
