import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_figure_input_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Whether search engines may show the product and, behind a touch, how much of it.
class SearchRulesWidget extends StatefulWidget {
  const SearchRulesWidget({super.key, required this.form});

  final AddProductController form;

  @override
  State<SearchRulesWidget> createState() => _SearchRulesWidgetState();
}

class _SearchRulesWidgetState extends State<SearchRulesWidget> {
  static const String _yes = '1';
  static const String _no = '0';

  bool _isWhole = false;

  AddProductController get _form => widget.form;
  MetaSeoInfo get _rules => _form.metaSeoInfo!;
  String _words(String key) => getTranslated(key, context)!;

  void _change(void Function() how) {
    how();
    _form.updateState();
  }

  /// Whoever hides the product hides all of it, and the other way round.
  void _allow(bool isAllowed) => _change(() => _rules
    ..metaIndex = isAllowed ? 'index' : 'noindex'
    ..metaNoFollow = isAllowed ? 'follow' : 'nofollow'
    ..metaNoImageIndex = isAllowed ? _no : _yes
    ..metaNoArchive = isAllowed ? _no : _yes
    ..metaNoSnippet = isAllowed ? _no : _yes);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooSegmentsWidget<bool>(
            segments: <bool, String>{
              true: _words('index'),
              false: _words('no_index'),
            },
            chosen: _rules.metaIndex != 'noindex',
            onChosen: _allow,
          ),
          const SizedBox(height: 8),
          _whole(),
          LavkooGrowWidget(
            child: _isWhole
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[..._refusals(), ..._limits()]),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      );

  Widget _whole() => Semantics(
        expanded: _isWhole,
        child: TextButton.icon(
          onPressed: () => setState(() => _isWhole = !_isWhole),
          icon: Icon(
              _isWhole ? Icons.keyboard_arrow_up_rounded : Icons.tune_rounded),
          label: Text(_words('how_much_may_be_shown')),
        ),
      );

  List<Widget> _refusals() => <Widget>[
        LavkooSwitchFieldWidget(
          title: _words('no_follow'),
          value: _rules.metaNoFollow == 'nofollow',
          onChanged: (bool isOn) =>
              _change(() => _rules.metaNoFollow = isOn ? 'nofollow' : _no),
        ),
        LavkooSwitchFieldWidget(
          title: _words('no_archive'),
          value: _rules.metaNoArchive == _yes,
          onChanged: (bool isOn) =>
              _change(() => _rules.metaNoArchive = isOn ? _yes : _no),
        ),
        LavkooSwitchFieldWidget(
          title: _words('no_image_index'),
          value: _rules.metaNoImageIndex == _yes,
          onChanged: (bool isOn) =>
              _change(() => _rules.metaNoImageIndex = isOn ? _yes : _no),
        ),
        LavkooSwitchFieldWidget(
          title: _words('no_snippet'),
          value: _rules.metaNoSnippet == _yes,
          onChanged: (bool isOn) =>
              _change(() => _rules.metaNoSnippet = isOn ? _yes : _no),
        ),
      ];

  List<Widget> _limits() => <Widget>[
        _limit(
          name: 'max_snippet',
          note: 'maximum_characters_for',
          isOn: _rules.metaMaxSnippet == _yes,
          onChanged: (bool isOn) => _rules.metaMaxSnippet = isOn ? _yes : _no,
          field: ProductFigureInputWidget.count(
            controller: _form.maxSnippetController,
            label: _words('input_snippet_value'),
            onChanged: (String letters) =>
                _change(() => _rules.metaMaxSnippetValue = letters),
          ),
        ),
        _limit(
          name: 'max_video_preview',
          note: 'maximum_seconds_for_the_video',
          isOn: _rules.metaMaxVideoPreview == _yes,
          onChanged: (bool isOn) =>
              _rules.metaMaxVideoPreview = isOn ? _yes : _no,
          field: ProductFigureInputWidget.count(
            controller: _form.maxImagePreviewController,
            label: _words('input_max_video_preview_value'),
            onChanged: (String seconds) =>
                _change(() => _rules.metaMaxVideoPreviewValue = seconds),
          ),
        ),
        _limit(
          name: 'max_image_preview',
          note: 'determine_the_maximum_size_or',
          isOn: _rules.metaMaxImagePreview == _yes,
          onChanged: (bool isOn) =>
              _rules.metaMaxImagePreview = isOn ? _yes : _no,
          field: LavkooSegmentsWidget<String>(
            segments: <String, String>{
              for (final String size in AddProductController.imagePreviewType)
                size: _words(size),
            },
            chosen: _form.imagePreviewSelectedType,
            onChosen: (String size) => _form.setImagePreviewType(size, true),
          ),
        ),
      ];

  Widget _limit({
    required String name,
    required String note,
    required bool isOn,
    required ValueChanged<bool> onChanged,
    required Widget field,
  }) =>
      Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
            border: Border(
                top: BorderSide(color: LavkooPalette.of(context).border))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooSwitchFieldWidget(
              title: _words(name),
              note: _words(note),
              value: isOn,
              onChanged: (bool isOn) => _change(() => onChanged(isOn)),
            ),
            if (isOn) ...<Widget>[const SizedBox(height: 10), field],
          ],
        ),
      );
}
