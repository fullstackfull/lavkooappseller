import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Turns the second key of a task of one shop, or takes it out: the shop, the task among those the server puts up for a decision,
/// and why.
class PlatformSellerTaskSheet extends StatefulWidget {
  const PlatformSellerTaskSheet._(
      {required this.controller, required this.tasks});

  final PlatformAdminController controller;

  /// What may be decided about, with the server's sentence about each.
  final Map<String, String> tasks;

  static Future<void> show(BuildContext context,
      {required Map<String, String> tasks}) {
    final PlatformAdminController controller =
        context.read<PlatformAdminController>();

    return showLavkooSheet<void>(context,
        (_) => PlatformSellerTaskSheet._(controller: controller, tasks: tasks));
  }

  @override
  State<PlatformSellerTaskSheet> createState() =>
      _PlatformSellerTaskSheetState();
}

class _PlatformSellerTaskSheetState extends State<PlatformSellerTaskSheet> {
  final TextEditingController _sellerId = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String? _task;
  PlatformAdminFailure? _refusal;

  static const int _longestReason = 2000;

  @override
  void dispose() {
    _sellerId.dispose();
    _note.dispose();
    super.dispose();
  }

  /// A decision needs a shop and a task; the reason is the operator's to give or not.
  bool get _canDecide =>
      _task != null && int.tryParse(_sellerId.text.trim()) != null;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, _) {
          final bool isBusy = widget.controller.isDecidingSellerTask;

          return LavkooSheetWidget(
            title: getTranslated('platform_admin_decide_seller_task', context)!,
            above: _refusal == null
                ? null
                : PlatformAdminFailureBanner(failure: _refusal!),
            actions: <Widget>[
              LavkooGraveButtonWidget(
                icon: Icons.block_rounded,
                text: getTranslated(
                    'platform_admin_withhold_seller_task', context)!,
                onPressed: _canDecide && !isBusy
                    ? () => _decide(PlatformSellerTaskDecision.withheld)
                    : null,
              ),
              LavkooBusyButtonWidget(
                icon: Icons.key_rounded,
                text: getTranslated(
                    'platform_admin_approve_seller_task', context)!,
                isBusy: isBusy,
                onPressed: _canDecide
                    ? () => _decide(PlatformSellerTaskDecision.approved)
                    : null,
              ),
            ],
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PlatformTextField(
                    name: getTranslated(
                        'platform_admin_seller_task_shop', context)!,
                    controller: _sellerId,
                    isRequired: true,
                    keyboard: TextInputType.number,
                    formatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    onChanged: (_) => setState(() {}),
                  ),
                  PlatformChipRow<String>(
                    options: <PlatformChipOption<String>>[
                      for (final String task in widget.tasks.keys)
                        PlatformChipOption<String>(
                            value: task,
                            label: PlatformServerWords.task(context, task)),
                    ],
                    selected: _task,
                    onSelected: (String task) => setState(() => _task = task),
                    drawnAs: _hung,
                    laidOut: (List<Widget> tasks) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 9,
                        children: tasks),
                  ),
                  const SizedBox(height: 18),
                  PlatformTextField(
                    name: getTranslated(
                        'platform_admin_seller_task_reason', context)!,
                    controller: _note,
                    lines: 2,
                    most: _longestReason,
                  ),
                ]),
          );
        },
      );

  /// A task as the key that hangs on its hook, with what it opens.
  Widget _hung(PlatformChipOption<String> task, bool isChosen) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final Color ink = isChosen ? light.onLamp : palette.text;

    return AnimatedContainer(
      duration: LavkooMotion.of(context).duration,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: isChosen ? light.lampGradient : null,
        borderRadius: BorderRadius.circular(LavkooShape.photo),
        border:
            Border.all(color: isChosen ? light.lampEdge : palette.strongBorder),
      ),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Icon(isChosen ? Icons.key_rounded : Icons.key_outlined,
            size: 21, color: isChosen ? ink : palette.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(task.label,
                    style: LavkooType.words(15, FontWeight.w700, ink)
                        .copyWith(height: 1.35)),
                Text(
                    PlatformServerWords.taskMeans(
                        context, task.value, widget.tasks[task.value] ?? ''),
                    style: LavkooType.note.copyWith(
                        height: 1.45,
                        color: isChosen ? ink : palette.secondText)),
              ]),
        ),
      ]),
    );
  }

  Future<void> _decide(String decision) async {
    final int? sellerId = int.tryParse(_sellerId.text.trim());
    final String? task = _task;
    if (sellerId == null || task == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _refusal = null);
    final PlatformAdminFailure? refusal = await withAFreshProof(
      context,
      widget.controller,
      () => widget.controller.decideSellerTask(
        sellerId: sellerId,
        task: task,
        decision: decision,
        note: _note.text.trim(),
      ),
      title: getTranslated('platform_admin_decide_seller_task', context),
    );

    if (!mounted) return;
    if (refusal != null) return setState(() => _refusal = refusal);

    LavkooHaptics.success();
    Navigator.of(context).pop();
  }
}
