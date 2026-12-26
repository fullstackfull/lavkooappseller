import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';


class GenerateTitleBottomSheet extends StatefulWidget {
  final List<Language>? languageList;
  final TabController? tabController;
  final List<TextEditingController>? nameControllerList;
  const GenerateTitleBottomSheet({super.key, this.nameControllerList, this.languageList, this.tabController});

  @override
  State<GenerateTitleBottomSheet> createState() => _GenerateTitleBottomSheetState();
}

class _GenerateTitleBottomSheetState extends State<GenerateTitleBottomSheet> {

  final TextEditingController _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<AiController>(context,listen: false).initializeKeyWords();
  }

  void _addKeyword(AiController aiController, String keyword) {
    if (keyword.isEmpty) return;
    aiController.setKeyWord(keyword);
    _titleController.text = '';
  }

  void _use(String title) {
    Provider.of<AddProductController>(context, listen: false).setTitle(widget.tabController!.index, title, isUpdate: true);
    Navigator.of(context).pop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    String words(String key) => getTranslated(key, context) ?? '';
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle note = robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText);

    return Consumer<AiController>(
      builder: (context, aiController, _) {
        final List<String> suggestions = aiController.titleSuggestionModel?.data?.titles ?? const [];

        return LavkooSheetWidget(
          title: words('generate_product_name'),
          actions: [
            LavkooBusyButtonWidget(
              text: words('generate_food_name'),
              icon: Icons.auto_awesome_rounded,
              isBusy: aiController.isLoading,
              onPressed: () {
                if (aiController.keyWordList.isEmpty) {
                  showCustomSnackBarWidget(getTranslated('please_add_a_keyword_to_generate_food_name', context), context);
                } else {
                  aiController.generateTitleSuggestions();
                }
              },
            ),
          ],
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${words('great')} ${words('now_tell_me_which_product_you_want_to_create_just_type_it_simply_like')}',
                style: robotoMedium.copyWith(fontSize: 14.5, height: 1.6, color: palette.text)),
            const SizedBox(height: 6),
            Text('• ${words('enter_some_keywords_you_want_in_the_name')}', style: note),
            Text('• ${words('or_you_can_give_related_title_we_will_generate_some_new_title_for_you')}', style: note),
            Text(words('feel_free_to_describe_it_your_own_way'), style: note),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.done,
              onSubmitted: (String name) => _addKeyword(aiController, name),
              decoration: InputDecoration(
                isDense: true,
                labelText: words('keyword'),
                hintText: words('enter_sample_keyword'),
                contentPadding: const EdgeInsets.all(14),
                suffixIcon: IconButton(
                  tooltip: words('add'),
                  onPressed: () => _addKeyword(aiController, _titleController.text.trim()),
                  icon: Icon(Icons.add_circle_rounded, color: palette.primary),
                ),
              ),
            ),
            if (aiController.keyWordList.isNotEmpty) ...[
              const SizedBox(height: 10),
              ProductChosenWidget(
                names: [for (final String? keyword in aiController.keyWordList) keyword!],
                onRemoved: aiController.removeKeyWord,
              ),
            ],
            if (aiController.isLoading)
              Padding(padding: EdgeInsets.only(top: 20), child: AiAtWorkWidget()),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(words('suggested_food_name'), style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
              const SizedBox(height: 6),
              for (final (int index, String title) in suggestions.indexed) ...[
                if (index > 0) const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Expanded(child: Text(title, style: robotoRegular.copyWith(height: 1.5, color: palette.text))),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => _use(title),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(words('use')),
                    ),
                  ]),
                ),
              ],
            ],
          ]),
        );
      },
    );
  }
}
