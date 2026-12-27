import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// ONE market's decisions about its shops' DELEGATED tasks (GCC-20 level 2, L2-6).
///
/// **THE SCREEN SAYS, FIRST, THAT A DECISION GRANTS NOTHING.** "Approve a task"
/// could otherwise be read as handing one out, and it is the opposite: the tasks
/// are already keys of a shop's own permission catalogue, an approval lets a
/// permission the shop's OWNER already delegated go on applying, and withholding
/// one only narrows. The shop's owner is never held to it at all.
///
/// The tasks, their sentences and the list of what this action deliberately CANNOT
/// decide about are the SERVER's, not hard-coded here, so a scope that changes on
/// the server changes on the screen with it. So is [PlatformSellerTaskApprovalPage.enforced]:
/// the platform ships with the enforcement off, and a screen that did not say so
/// would be promising something it does not do.
///
/// The log is append-only, so there is no edit and no delete here -- there is none
/// in the API either. A reversal is a new decision.
class PlatformAdminSellerTaskApprovalsScreen extends StatefulWidget {
  const PlatformAdminSellerTaskApprovalsScreen({super.key});

  @override
  State<PlatformAdminSellerTaskApprovalsScreen> createState() =>
      _PlatformAdminSellerTaskApprovalsScreenState();
}

class _PlatformAdminSellerTaskApprovalsScreenState
    extends State<PlatformAdminSellerTaskApprovalsScreen> {
  final TextEditingController _sellerId = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String? _task;

  @override
  void dispose() {
    _sellerId.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller,
          Widget? child) {
        if (controller.sellerTaskApprovalsNeedOneMarket) {
          return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: <Widget>[
            PlatformMarketSelector(controller: controller, onChanged: controller.loadSellerTaskApprovals),
            PlatformAdminEmpty(icon: Icons.public_rounded, text: getTranslated(
                  'platform_admin_seller_tasks_choose_market', context)!),
          ]);
        }

        final List<PlatformSellerTaskApprovalModel>? approvals =
            controller.sellerTaskApprovals;
        final PlatformSellerTaskApprovalPage? scope =
            controller.sellerTaskApprovalScope;
        final PlatformAdminFailure? failure =
            controller.sellerTaskApprovalsFailure;

        return RefreshIndicator(
          onRefresh: () => controller.loadSellerTaskApprovals(force: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: <Widget>[
              PlatformMarketSelector(controller: controller, onChanged: controller.loadSellerTaskApprovals),
              const SizedBox(height: 16),
              Text(
                getTranslated(
                    'platform_admin_seller_tasks_explainer', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5,
                    color: Theme.of(context).hintColor),
              ),
              if (scope != null && !scope.enforced) ...<Widget>[
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text(
                  getTranslated(
                      'platform_admin_seller_tasks_not_enforced', context)!,
                  style: robotoMedium.copyWith(
                      fontSize: 13.5,
                      color: Theme.of(context).colorScheme.primary),
                ),
              ],
              const SizedBox(height: Dimensions.paddingSizeDefault),
              if (controller.canDecideSellerTasks && scope != null)
                ..._decider(context, controller, scope),
              if (failure != null) ...<Widget>[
                PlatformAdminFailureBanner(failure: failure),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              if (approvals == null)
                const SizedBox(height: 240, child: PlatformAdminLoader())
              else if (approvals.isEmpty)
                PlatformAdminEmpty(text: getTranslated(
                        'platform_admin_no_seller_task_decisions', context)!)
              else
                ...approvals.map((PlatformSellerTaskApprovalModel one) =>
                    _tile(context, one)),
              if (controller.sellerTaskApprovalsHaveMore)
                Center(
                  child: controller.isLoadingMoreSellerTaskApprovals
                      ? const Padding(
                          padding:
                              EdgeInsets.all(Dimensions.paddingSizeDefault),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: controller.loadMoreSellerTaskApprovals,
                          child: Text(getTranslated(
                              'platform_admin_load_more', context)!),
                        ),
                ),
              if (scope != null && scope.notInScope.isNotEmpty)
                ..._outOfScope(context, scope),
              const SizedBox(height: Dimensions.paddingSizeLarge),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _decider(
    BuildContext context,
    PlatformAdminController controller,
    PlatformSellerTaskApprovalPage scope,
  ) =>
      <Widget>[
        TextField(
          controller: _sellerId,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly
          ],
          decoration: InputDecoration(
            labelText:
                getTranslated('platform_admin_seller_task_shop', context),
          ),
          onChanged: (String _) => setState(() {}),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        PlatformChipRow<String>(
          options: scope.tasksInScope.keys
              .map((String task) =>
                  PlatformChipOption<String>(value: task, label: PlatformServerWords.task(context, task)))
              .toList(),
          selected: _task,
          onSelected: (String task) => setState(() => _task = task),
        ),
        if (_task != null) ...<Widget>[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(
            PlatformServerWords.taskMeans(context, _task!, scope.tasksInScope[_task] ?? ''),
            style: robotoRegular.copyWith(
                fontSize: 13.5,
                color: Theme.of(context).hintColor),
          ),
        ],
        const SizedBox(height: Dimensions.paddingSizeSmall),
        TextField(
          controller: _note,
          maxLines: 2,
          maxLength: 2000,
          decoration: InputDecoration(
            labelText:
                getTranslated('platform_admin_seller_task_reason', context),
          ),
        ),
        if (controller.isDecidingSellerTask)
          const Padding(
            padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          )
        else
          Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: <Widget>[
            TextButton.icon(
              style: platformActionStyle(context, color: Theme.of(context).colorScheme.error),
              onPressed: _canDecide
                  ? () => _decide(
                      context, controller, PlatformSellerTaskDecision.withheld)
                  : null,
              icon: const Icon(Icons.block_outlined,
                  size: Dimensions.fontSizeDefault),
              label: Text(getTranslated(
                  'platform_admin_withhold_seller_task', context)!),
            ),
            TextButton.icon(
              style: platformActionStyle(context),
              onPressed: _canDecide
                  ? () => _decide(
                      context, controller, PlatformSellerTaskDecision.approved)
                  : null,
              icon: const Icon(Icons.verified_user_outlined,
                  size: Dimensions.fontSizeDefault),
              label: Text(getTranslated(
                  'platform_admin_approve_seller_task', context)!),
            ),
          ]),
        if (controller.decideSellerTaskFailure != null) ...<Widget>[
          PlatformAdminFailureBanner(
              failure: controller.decideSellerTaskFailure!),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ],
        const SizedBox(height: Dimensions.paddingSizeSmall),
      ];

  List<Widget> _outOfScope(
          BuildContext context, PlatformSellerTaskApprovalPage scope) =>
      <Widget>[
        const SizedBox(height: Dimensions.paddingSizeDefault),
        Text(
          getTranslated('platform_admin_seller_tasks_not_in_scope', context)!,
          style: robotoMedium.copyWith(fontSize: 13.5),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        ...scope.notInScope.entries
            .map((MapEntry<String, String> entry) => Padding(
                  padding: const EdgeInsets.only(
                      bottom: Dimensions.paddingSizeExtraSmall),
                  child: Text(
                    '${PlatformServerWords.task(context, entry.key)} — ${PlatformServerWords.taskWhyNot(context, entry.key, entry.value)}',
                    style: robotoRegular.copyWith(
                        fontSize: 13.5,
                        color: Theme.of(context).hintColor),
                  ),
                )),
      ];

  Widget _tile(
          BuildContext context, PlatformSellerTaskApprovalModel approval) =>
      Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        child: PlatformAdminPanel(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(children: <Widget>[
                  Icon(
                    approval.isApproved
                        ? Icons.verified_user_outlined
                        : Icons.block_outlined,
                    size: Dimensions.fontSizeLarge,
                    color: approval.isApproved
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  Expanded(
                    child: Text(
                      '#${approval.sellerId} · ${PlatformServerWords.task(context, approval.task)}',
                      style: robotoMedium.copyWith(
                          fontSize: 15),
                    ),
                  ),
                  Text(
                    getTranslated(
                      approval.isApproved
                          ? 'platform_admin_seller_task_approved'
                          : 'platform_admin_seller_task_withheld',
                      context,
                    )!,
                    style: robotoMedium.copyWith(
                      fontSize: 13.5,
                      color: approval.isApproved
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ]),
                if (approval.means.isNotEmpty) ...<Widget>[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Text(
                    PlatformServerWords.taskMeans(context, approval.task, approval.means),
                    style: robotoRegular.copyWith(
                        fontSize: 13.5,
                        color: Theme.of(context).hintColor),
                  ),
                ],
                if (approval.note != null &&
                    approval.note!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Text(approval.note!,
                      style: robotoRegular.copyWith(
                          fontSize: 13.5)),
                ],
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                Text(
                  '#${approval.decidedBy}'
                  '${approval.decidedAt == null ? '' : ' · ${PlatformAdminTexts.moment(approval.decidedAt!)}'}',
                  style: robotoRegular.copyWith(
                      fontSize: 13.5,
                      color: Theme.of(context).hintColor),
                ),
              ]),
        ),
      );

  /// A decision needs a shop and a task; the reason is the operator's to give or not.
  bool get _canDecide =>
      _task != null && int.tryParse(_sellerId.text.trim()) != null;

  Future<void> _decide(BuildContext context, PlatformAdminController controller,
      String decision) async {
    final int? sellerId = int.tryParse(_sellerId.text.trim());
    final String? task = _task;
    if (sellerId == null || task == null) return;

    final PlatformAdminFailure? failure = await withAFreshProof(
      context,
      controller,
      () => controller.decideSellerTask(
        sellerId: sellerId,
        task: task,
        decision: decision,
        note: _note.text.trim(),
      ),
    );

    if (!context.mounted || failure != null) return;

    _note.clear();
    setState(() {});
  }
}
