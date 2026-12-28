import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_head.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A page opened from a list of the shell, drawn in the place of that list, with its name in the bar of the shell.
///
/// It is not a route of its own, so a session the server ends takes it away with the rest of the shell. The back of the
/// phone leaves it as the arrow in the bar does, and nothing that was typed is left behind without a question.
class PlatformInsidePage extends StatefulWidget {
  const PlatformInsidePage({
    super.key,
    required this.title,
    required this.onBack,
    required this.children,
    this.note,
    this.foot,
    this.onRefresh,
    this.hasUnsaved = false,
  });

  final String title;

  /// What the page is about, where its name does not say it: the market, the page of the shop.
  final String? note;
  final VoidCallback onBack;
  final List<Widget> children;

  /// What to do about the page, in reach of the thumb.
  final Widget? foot;
  final Future<void> Function()? onRefresh;
  final bool hasUnsaved;

  @override
  State<PlatformInsidePage> createState() => _PlatformInsidePageState();
}

class _PlatformInsidePageState extends State<PlatformInsidePage> {
  PlatformHead? _head;

  Future<void> _leave() async {
    final bool mayLeave = !widget.hasUnsaved ||
        await askThePlatformOperator(
          context,
          title: getTranslated('platform_admin_leave_unsaved', context)!,
          question:
              getTranslated('platform_admin_leave_unsaved_question', context)!,
        );
    if (mayLeave) widget.onBack();
  }

  /// The bar is drawn before this page is, and is told after it.
  void _tellTheBar({required bool isSeen}) {
    final PlatformHead? head = _head;
    if (head == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) =>
        isSeen && mounted ? head.show(this, widget.title) : head.leave(this));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _head = Provider.of<PlatformHead?>(context, listen: false);
  }

  @override
  void dispose() {
    _tellTheBar(isSeen: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isSeen = Visibility.of(context);
    _tellTheBar(isSeen: isSeen);

    final Widget body = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      children: <Widget>[
        if (widget.note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(widget.note!,
                textAlign: TextAlign.center,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.mutedText)),
          ),
        ...widget.children,
      ],
    );

    return PopScope(
      canPop: !isSeen,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _leave();
      },
      child: Column(children: <Widget>[
        Expanded(
          child: widget.onRefresh == null
              ? body
              : RefreshIndicator(
                  onRefresh: widget.onRefresh!,
                  color: palette.onPrimary,
                  backgroundColor: palette.primary,
                  child: body,
                ),
        ),
        if (widget.foot != null) widget.foot!,
      ]),
    );
  }
}
