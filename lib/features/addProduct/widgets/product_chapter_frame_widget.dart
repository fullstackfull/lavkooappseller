import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapters.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/genertate_count_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Gives [field] the place at which the page looks when [part] is missing.
typedef PlaceOfPart = Widget Function(ProductPart part, Widget field);

/// The page of one chapter: where one is among the five, the fields, and the way on over the thumb. The way on stays where
/// something is missing, and says beside the field what it is.
class ProductChapterFrameWidget extends StatefulWidget {
  const ProductChapterFrameWidget({
    super.key,
    required this.draft,
    required this.chapter,
    required this.builder,
  });

  final ProductDraft draft;
  final ProductChapter chapter;
  final List<Widget> Function(BuildContext context, PlaceOfPart at) builder;

  @override
  State<ProductChapterFrameWidget> createState() =>
      _ProductChapterFrameWidgetState();
}

class _ProductChapterFrameWidgetState extends State<ProductChapterFrameWidget> {
  final Map<ProductPart, GlobalKey> _places = <ProductPart, GlobalKey>{};

  ProductDraft get _draft => widget.draft;

  @override
  void initState() {
    super.initState();
    _draft.visit(widget.chapter);
  }

  Widget _at(ProductPart part, Widget field) =>
      KeyedSubtree(key: _places.putIfAbsent(part, GlobalKey.new), child: field);

  ProductChapter? get _next => _draft.isBlank
      ? ProductChapter.values.elementAtOrNull(widget.chapter.index + 1)
      : null;

  void _goOn() {
    FocusManager.instance.primaryFocus?.unfocus();
    final ProductPart? missing = _draft.firstFaultOf(widget.chapter);

    if (missing != null) {
      _draft.tries(widget.chapter);
      LavkooHaptics.warning();
      WidgetsBinding.instance.addPostFrameCallback((_) => _lookAt(missing));
    } else if (_next case final ProductChapter next) {
      next.openInstead(context, _draft);
    } else {
      Navigator.pop(context);
    }
  }

  void _lookAt(ProductPart part) {
    final BuildContext? place = _places[part]?.currentContext;
    if (place == null || !mounted) return;

    Scrollable.ensureVisible(place,
        alignment: .2,
        duration: LavkooMotion.of(context).duration,
        curve: LavkooMotion.travel);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _draft,
        builder: (BuildContext context, _) => Scaffold(
          appBar: CustomAppBarWidget(
            title: widget.chapter.titleIn(context, _draft),
            centerTitle: false,
            isAction: true,
            isFilter: true,
            widget: const GeneratesLeftCount(),
          ),
          body: Column(children: <Widget>[
            _marks(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(top: 10, bottom: 28),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.builder(context, _at)),
              ),
            ),
            LavkooBottomBarWidget(children: <Widget>[
              LavkooBusyButtonWidget(text: _wayOn(context), onPressed: _goOn),
            ]),
          ]),
        ),
      );

  String _wayOn(BuildContext context) => _next == null
      ? getTranslated('done', context)!
      : '${getTranslated('next', context)}: ${_next!.titleIn(context, _draft)}';

  Widget _marks() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(spacing: 6, children: <Widget>[
          for (final ProductChapter chapter in ProductChapter.values)
            Expanded(
              child: _ChapterMark(
                chapter: chapter,
                name: chapter.titleIn(context, _draft),
                isHere: chapter == widget.chapter,
                isDone: _draft.isDone(chapter),
                onTap: () => chapter.openInstead(context, _draft),
              ),
            ),
        ]),
      );
}

/// A chapter in the small row over the page: its drawing, or a tick once it is done, over a line that is lit where one is.
class _ChapterMark extends StatelessWidget {
  const _ChapterMark({
    required this.chapter,
    required this.name,
    required this.isHere,
    required this.isDone,
    required this.onTap,
  });

  final ProductChapter chapter;
  final String name;
  final bool isHere;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color ink = isHere
        ? palette.text
        : isDone
            ? palette.success
            : palette.mutedText;

    return Semantics(
      button: true,
      selected: isHere,
      label:
          isDone && !isHere ? '$name: ${getTranslated('done', context)}' : name,
      excludeSemantics: true,
      onTap: isHere ? null : onTap,
      child: Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: InkResponse(
          radius: 30,
          onTap: isHere
              ? null
              : () {
                  LavkooHaptics.selection();
                  onTap();
                },
          child: SizedBox(
            height: LavkooShape.touch,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(isDone && !isHere ? Icons.check_rounded : chapter.icon,
                    size: 20, color: ink),
                const SizedBox(height: 7),
                AnimatedContainer(
                  duration: LavkooMotion.of(context).duration,
                  height: isHere ? 4 : 3,
                  decoration: BoxDecoration(
                    color: isHere
                        ? palette.accent
                        : isDone
                            ? palette.success.withValues(alpha: .5)
                            : palette.strongFill,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
