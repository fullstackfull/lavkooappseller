import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One line of a suggestion: the name of the field, where it is more than one field, and what would stand in it.
typedef SuggestedFact = ({String? name, String words});

/// A quiet pen beside a part of a form. The helper writes on a slip of its own under the part, and changes nothing in it
/// until somebody takes the suggestion over. In a shop without the helper only [head] is there.
class HelperPenWidget<T extends Object> extends StatefulWidget {
  const HelperPenWidget({
    super.key,
    required this.head,
    required this.about,
    required this.ask,
    required this.facts,
    required this.onTake,
    this.whyNot,
    this.asksAtOnce = false,
  });

  /// What the pen lies beside.
  final Widget head;

  /// The part it writes, for whoever hears the page.
  final String about;
  final Future<HelpersAnswer<T>> Function() ask;
  final List<SuggestedFact> Function(T suggestion) facts;
  final ValueChanged<T> onTake;

  /// Why it cannot be asked yet, in the words of the reader.
  final String? whyNot;

  /// The product was read from a picture: it begins without being touched.
  final bool asksAtOnce;

  static bool isOffered(BuildContext context) =>
      context.read<SplashController>().configModel?.isAiFeatureActive == 1;

  @override
  State<HelperPenWidget<T>> createState() => _HelperPenWidgetState<T>();
}

class _HelperPenWidgetState<T extends Object>
    extends State<HelperPenWidget<T>> {
  bool _isWriting = false;
  T? _suggestion;
  String? _whyNot;

  @override
  void initState() {
    super.initState();
    if (widget.asksAtOnce && widget.whyNot == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
    }
  }

  Future<void> _ask() async {
    if (!mounted) return;
    if (widget.whyNot != null) {
      setState(() => _whyNot = widget.whyNot);
      return;
    }

    setState(() {
      _isWriting = true;
      _whyNot = null;
      _suggestion = null;
    });
    final HelpersAnswer<T> answer = await widget.ask();
    if (!mounted) return;

    setState(() {
      _isWriting = false;
      _suggestion = answer.suggestion;
      _whyNot = answer.why;
    });
  }

  void _take() {
    final T suggestion = _suggestion!;
    LavkooHaptics.success();
    setState(() => _suggestion = null);
    widget.onTake(suggestion);
  }

  @override
  Widget build(BuildContext context) {
    if (!HelperPenWidget.isOffered(context)) return widget.head;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          Expanded(child: widget.head),
          const SizedBox(width: 10),
          LavkooRoundButtonWidget(
            icon: Icons.auto_awesome_rounded,
            label:
                '${getTranslated('ask_the_helper', context)}: ${widget.about}',
            size: LavkooShape.touch,
            isBusy: _isWriting,
            onTap: _ask,
          ),
        ]),
        LavkooGrowWidget(
          child: _suggestion != null
              ? _slip(context, _suggestion!)
              : _isWriting
                  ? _quietWords(getTranslated('generating', context)!,
                      LavkooPalette.of(context).mutedText)
                  : _whyNot != null
                      ? _quietWords(_whyNot!, LavkooPalette.of(context).warning)
                      : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _quietWords(String words, Color ink) => Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(words, style: LavkooType.note.copyWith(color: ink)),
        ),
      );

  Widget _slip(BuildContext context, T suggestion) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      liveRegion: true,
      container: true,
      child: LavkooPaperWidget(
        margin: const EdgeInsets.only(top: 12, bottom: 6),
        corner: LavkooShape.inner,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(getTranslated('the_helper_suggests', context)!,
                style: LavkooType.small.copyWith(color: palette.mutedText)),
            const SizedBox(height: 8),
            for (final SuggestedFact fact in widget.facts(suggestion))
              _fact(context, fact),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: <Widget>[
                TextButton(
                    onPressed: () => setState(() => _suggestion = null),
                    child: Text(getTranslated('leave_it_as_it_is', context)!)),
                OutlinedButton(
                    onPressed: _take,
                    child: Text(getTranslated('take_it_over', context)!)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fact(BuildContext context, SuggestedFact fact) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: fact.name == null
          ? LavkooNameText(fact.words,
              style: LavkooType.words(15, FontWeight.w600, palette.text)
                  .copyWith(height: 1.5))
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                  Expanded(
                      flex: 2,
                      child: Text(fact.name!,
                          style: LavkooType.note
                              .copyWith(color: palette.mutedText))),
                  const SizedBox(width: 10),
                  Expanded(
                      flex: 3,
                      child: LavkooNameText(fact.words,
                          style:
                              LavkooType.label.copyWith(color: palette.text))),
                ]),
    );
  }
}
