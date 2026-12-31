import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/product_questions/controllers/product_question_controller.dart';
import 'package:syriacosmeticsmanger/features/product_questions/domain/models/product_question.dart';
import 'package:syriacosmeticsmanger/features/product_questions/widgets/answer_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product_questions/widgets/question_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What customers ask about the products of the shop. An answer is shown to them once the platform approved it.
class ProductQuestionsScreen extends StatefulWidget {
  const ProductQuestionsScreen({super.key});

  @override
  State<ProductQuestionsScreen> createState() => _ProductQuestionsScreenState();
}

class _ProductQuestionsScreenState extends State<ProductQuestionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProductQuestionController>().choose(null);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('product_questions', context)),
        body: Consumer<ProductQuestionController>(
          builder: (BuildContext context, ProductQuestionController asked, _) =>
              RefreshIndicator(
            onRefresh: asked.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: <Widget>[
                Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                  for (final String? status in <String?>[
                    null,
                    ...ProductQuestion.statuses
                  ])
                    LavkooChipWidget(
                      label: getTranslated(
                          status == null ? 'all' : 'question_$status',
                          context)!,
                      count: (asked.counts[status] ?? 0) == 0
                          ? null
                          : asked.counts[status],
                      isChosen: asked.status == status,
                      onTap: () => asked.choose(status),
                    ),
                ]),
                const SizedBox(height: 18),
                ..._list(context, asked),
              ],
            ),
          ),
        ),
      );

  List<Widget> _list(BuildContext context, ProductQuestionController asked) {
    if (asked.questions.isEmpty) {
      return <Widget>[
        if (asked.isLoading)
          const LavkooBonesWidget(height: 130, count: 3)
        else
          LavkooUnreadWidget(
            why: asked.whyNotRead(),
            again: asked.load,
            waiting: LavkooEmptyWidget(
                scene: LavkooScene.chat,
                title: getTranslated('no_question_here', context)!,
                note: getTranslated(
                    'customers_ask_on_the_page_of_a_product', context)),
          ),
      ];
    }

    return <Widget>[
      for (final ProductQuestion one in asked.questions)
        Padding(
          key: ValueKey<int>(one.id),
          padding: const EdgeInsets.only(bottom: 26),
          child: QuestionWidget(
              question: one,
              onAnswer: () => showLavkooSheet<void>(
                  context, (_) => AnswerSheetWidget(question: one))),
        ),
      if (asked.hasMore)
        TextButton(
            onPressed: asked.isLoading ? null : asked.more,
            child: Text(getTranslated('see_more', context)!)),
    ];
  }
}
