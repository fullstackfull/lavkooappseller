import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_settling_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What was written about one support issue, and the answer to it. It is behind a key of its own: the list of issues
/// shows no word of a customer, and neither does this page say who the customer is.
Future<void> showPlatformConversation(
  BuildContext context, {
  required PlatformAdminOperationsController part,
  required PlatformSupportIssueModel issue,
}) {
  part
    ..forgetRefusal()
    ..openConversation(issue.id);

  return showLavkooSheet<void>(
          context, (_) => _Conversation(part: part, issue: issue))
      .whenComplete(part.forgetRefusal);
}

class _Conversation extends StatefulWidget {
  const _Conversation({required this.part, required this.issue});

  final PlatformAdminOperationsController part;
  final PlatformSupportIssueModel issue;

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final TextEditingController _answer = TextEditingController();

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _readAgain() {
    widget.part
      ..forgetRefusal()
      ..openConversation(widget.issue.id);
  }

  Future<void> _send(PlatformConversation conversation) async {
    FocusScope.of(context).unfocus();
    final bool isDone = await carryOutPlatformAct(
      context,
      part: widget.part,
      title: getTranslated('platform_admin_answer_customer', context)!,
      question:
          '${getTranslated('platform_admin_answer_customer_question', context)!}\n\n${_answer.text.trim()}',
      act: () => widget.part.answerCustomer(conversation, _answer.text),
      done: getTranslated('platform_admin_answer_is_sent', context)!,
    );
    if (isDone && mounted) _answer.clear();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[widget.part, _answer]),
        builder: (BuildContext context, _) => LavkooSheetWidget(
          title: widget.issue.subject ??
              '${getTranslated('platform_admin_support_issue', context)!} #${widget.issue.id}',
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PlatformRefusalView(part: widget.part, onReadAgain: _readAgain),
                PlatformHeldView<PlatformConversation>(
                  held: widget.part.conversation,
                  onRetry: _readAgain,
                  builder: _page,
                ),
              ]),
        ),
      );

  List<Widget> _page(BuildContext context, PlatformConversation conversation) {
    final List<PlatformIssueLine> lines = conversation.lines;

    return <Widget>[
      Text(
          listed(context, <String?>[
            '${getTranslated('platform_admin_support_issue', context)!} #${conversation.id}',
            PlatformAdminTexts.marketName(context, conversation.market),
          ]),
          style: LavkooType.note
              .copyWith(color: LavkooPalette.of(context).secondText)),
      const SizedBox(height: 16),
      for (final (int at, PlatformIssueLine line) in lines.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: LavkooBubbleWidget(
            isMine: line.isOfTheDesk,
            isLastOfRun: at == lines.length - 1 ||
                lines[at + 1].isOfTheDesk != line.isOfTheDesk,
            when: line.at == null ? null : DayNames.ago(context, line.at!),
            child: Text(<String>[
              if (line.text.isNotEmpty) line.text,
              if (line.pictures > 0)
                '${getTranslated('platform_admin_pictures_on_the_web', context)!}: ${line.pictures}',
            ].join('\n')),
          ),
        ),
      const SizedBox(height: 10),
      PlatformTextField(
        name: getTranslated('platform_admin_your_answer', context)!,
        controller: _answer,
        lines: 3,
        most: conversation.longest,
        isRequired: true,
      ),
      LavkooBusyButtonWidget(
        icon: Icons.send_rounded,
        text: getTranslated('platform_admin_answer_customer', context)!,
        isBusy: widget.part.isWriting,
        onPressed:
            _answer.text.trim().isEmpty ? null : () => _send(conversation),
      ),
    ];
  }
}
