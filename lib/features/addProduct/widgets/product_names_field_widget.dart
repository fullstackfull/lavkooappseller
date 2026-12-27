import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Names written one after the other, helped along by the [known] ones: authors, or publishing houses.
class ProductNamesFieldWidget extends StatelessWidget {
  const ProductNamesFieldWidget({
    super.key,
    required this.label,
    required this.known,
    required this.names,
    required this.onAdded,
    required this.onRemoved,
    this.onFocus,
  });

  final String label;
  final List<String> known;
  final List<String> names;
  final ValueChanged<String> onAdded;
  final ValueChanged<int> onRemoved;

  /// Told whenever the field is entered or left.
  final ValueChanged<bool>? onFocus;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    TextEditingController? typed;

    void add(String name) {
      if (name.trim().isNotEmpty) onAdded(name.trim());
      typed?.clear();
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) =>
                Autocomplete<String>(
              optionsViewOpenDirection: OptionsViewOpenDirection.mostSpace,
              optionsBuilder: (TextEditingValue value) => value.text.isEmpty
                  ? const Iterable<String>.empty()
                  : known.where((String name) =>
                      name.toLowerCase().contains(value.text.toLowerCase())),
              onSelected: add,
              fieldViewBuilder: (BuildContext context,
                  TextEditingController controller,
                  FocusNode node,
                  VoidCallback onComplete) {
                typed = controller;

                return Focus(
                  canRequestFocus: false,
                  onFocusChange: (bool isEntered) {
                    // A name that is still in the field belongs to the product as well.
                    if (!isEntered) add(controller.text);
                    onFocus?.call(isEntered);
                  },
                  child: TextField(
                    controller: controller,
                    focusNode: node,
                    onEditingComplete: onComplete,
                    onSubmitted: add,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.all(14),
                      labelText: label,
                      suffixIcon: IconButton(
                        tooltip: getTranslated('add', context),
                        onPressed: () => add(controller.text),
                        icon: Icon(Icons.add_rounded, color: palette.primary),
                      ),
                    ),
                  ),
                );
              },
              optionsViewBuilder: (BuildContext context,
                      AutocompleteOnSelected<String> onSelected,
                      Iterable<String> options) =>
                  Align(
                alignment: AlignmentDirectional.topStart,
                child: Container(
                  width: room.maxWidth,
                  constraints: const BoxConstraints(maxHeight: 220),
                  decoration:
                      LavkooShape.paper(context, corner: LavkooShape.inner),
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        shrinkWrap: true,
                        children: <Widget>[
                          for (final String option in options)
                            ListTile(
                                minTileHeight: LavkooShape.touch,
                                title: Text(option,
                                    style: robotoRegular.copyWith(
                                        color: palette.text)),
                                onTap: () => onSelected(option)),
                        ]),
                  ),
                ),
              ),
            ),
          ),
          if (names.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            ProductChosenWidget(names: names, onRemoved: onRemoved),
          ],
        ]);
  }
}

/// A field for one more of something, with the button that adds it.
class ProductAddFieldWidget extends StatelessWidget {
  const ProductAddFieldWidget({
    super.key,
    required this.label,
    required this.controller,
    required this.onAdd,
    this.isRequired = false,
    this.capitalization = TextCapitalization.none,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onAdd;
  final bool isRequired;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TextField(
      controller: controller,
      textCapitalization: capitalization,
      textInputAction: TextInputAction.done,
      onSubmitted: onAdd,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.all(14),
        label: Text.rich(TextSpan(children: <InlineSpan>[
          TextSpan(text: label),
          if (isRequired)
            TextSpan(text: ' *', style: TextStyle(color: palette.error)),
        ])),
        suffixIcon: IconButton(
          tooltip: getTranslated('add', context),
          onPressed: () => onAdd(controller.text),
          icon: Icon(Icons.add_circle_rounded, color: palette.primary),
        ),
      ),
    );
  }
}

/// What was chosen so far, each with the way to take it back.
class ProductChosenWidget extends StatelessWidget {
  const ProductChosenWidget(
      {super.key, required this.names, required this.onRemoved, this.dotOf});

  final List<String> names;
  final ValueChanged<int> onRemoved;
  final Color? Function(int index)? dotOf;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Wrap(spacing: 8, runSpacing: 4, children: <Widget>[
      for (final (int index, String name) in names.indexed)
        InputChip(
          avatar: dotOf?.call(index) == null
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                      color: dotOf!(index),
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.border)),
                  child: const SizedBox.square(dimension: 18)),
          backgroundColor: palette.surfaceAlt,
          label: Text(name),
          deleteIcon:
              Icon(Icons.close_rounded, size: 18, color: palette.mutedText),
          deleteButtonTooltipMessage: getTranslated('delete', context),
          onDeleted: () => onRemoved(index),
        ),
    ]);
  }
}
