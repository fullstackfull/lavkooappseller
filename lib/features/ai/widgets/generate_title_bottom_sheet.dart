import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A few words go in, and names come out on slips of paper; a touch takes one for the product.
class GenerateTitleBottomSheet extends StatefulWidget {
  const GenerateTitleBottomSheet(
      {super.key, required this.draft, required this.language});

  final ProductDraft draft;
  final int language;

  @override
  State<GenerateTitleBottomSheet> createState() =>
      _GenerateTitleBottomSheetState();
}

class _GenerateTitleBottomSheetState extends State<GenerateTitleBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  bool _isWriting = false;
  List<String> _names = <String>[];
  String? _whyNot;

  AiController get _helper => widget.draft.helper;

  @override
  void initState() {
    super.initState();
    _helper.initializeKeyWords();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final String typed = _titleController.text.trim();
    if (typed.isNotEmpty) {
      _helper.setKeyWord(typed);
      _titleController.clear();
    }
    if (_helper.keyWordList.isEmpty) {
      setState(() => _whyNot = getTranslated(
          'please_add_a_keyword_to_generate_food_name', context));
      return;
    }

    setState(() {
      _isWriting = true;
      _whyNot = null;
    });
    final HelpersAnswer<List<String>> answer =
        await _helper.generateTitleSuggestions();
    if (!mounted) return;

    setState(() {
      _isWriting = false;
      _names = answer.suggestion ?? <String>[];
      _whyNot = answer.why;
    });
  }

  void _use(String name) {
    widget.draft.form.setTitle(widget.language, name, isUpdate: true);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String words(String key) => getTranslated(key, context)!;
    context.watch<AiController>();

    return LavkooSheetWidget(
      title: words('generate_product_name'),
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: words('generate_food_name'),
          icon: Icons.auto_awesome_rounded,
          isBusy: _isWriting,
          onPressed: _ask,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
              words(
                  'now_tell_me_which_product_you_want_to_create_just_type_it_simply_like'),
              style: LavkooType.label.copyWith(color: palette.text)),
          const SizedBox(height: 4),
          Text(
              '${words('enter_some_keywords_you_want_in_the_name')} ${words('or_you_can_give_related_title_we_will_generate_some_new_title_for_you')}',
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.mutedText)),
          const SizedBox(height: 16),
          ProductNamesFieldWidget(
            label: words('keyword'),
            placeholder: words('enter_sample_keyword'),
            controller: _titleController,
            names: _helper.keyWordList,
            onAdded: _helper.setKeyWord,
            onRemoved: _helper.removeKeyWord,
            fault: _whyNot,
          ),
          LavkooGrowWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_names.isNotEmpty) ...<Widget>[
                  Text(words('suggested_food_name'),
                      style: LavkooType.title.copyWith(color: palette.text)),
                  const SizedBox(height: 10),
                ],
                for (final String name in _names) _slip(context, name),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _slip(BuildContext context, String name) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaperWidget(
      margin: const EdgeInsets.only(bottom: 10),
      corner: LavkooShape.inner,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 14, 13),
      onTap: () => _use(name),
      child: Row(children: <Widget>[
        Expanded(
          child: LavkooNameText(name,
              style: LavkooType.words(15, FontWeight.w700, palette.text)
                  .copyWith(height: 1.4)),
        ),
        const SizedBox(width: 12),
        Text(getTranslated('use', context)!,
            style: LavkooType.label.copyWith(color: palette.primary)),
      ]),
    );
  }
}
