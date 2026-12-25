import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A page opened from a list of the shell, drawn in the place of that list.
///
/// It is not a route of its own, so a session the server ends takes it away with the rest of the shell. The back of the
/// phone leaves it as its own arrow does, and nothing that was typed is left behind without a question.
class PlatformInsidePage extends StatelessWidget {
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
  final String? note;
  final VoidCallback onBack;
  final List<Widget> children;

  /// What to do about the page, in reach of the thumb.
  final Widget? foot;
  final Future<void> Function()? onRefresh;
  final bool hasUnsaved;

  Future<void> _leave(BuildContext context) async {
    final bool mayLeave = !hasUnsaved ||
        await askThePlatformOperator(
          context,
          title: getTranslated('platform_admin_leave_unsaved', context)!,
          question:
              getTranslated('platform_admin_leave_unsaved_question', context)!,
        );
    if (mayLeave) onBack();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Widget body = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: children,
    );

    return PopScope(
      canPop: !Visibility.of(context),
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _leave(context);
      },
      child: Column(children: <Widget>[
        DecoratedBox(
          decoration: LavkooShape.bar(context, isAtFoot: false),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 16, 4),
            child: Row(children: <Widget>[
              IconButton(
                tooltip: getTranslated('back', context),
                onPressed: () => _leave(context),
                icon: Icon(Icons.arrow_back_rounded, color: palette.primary),
              ),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: robotoBold.copyWith(
                                fontSize: 16, color: palette.text)),
                      ),
                      if (note != null)
                        Text(note!,
                            style: robotoRegular.copyWith(
                                fontSize: 12.5, color: palette.mutedText)),
                    ]),
              ),
            ]),
          ),
        ),
        Expanded(
          child: onRefresh == null
              ? body
              : RefreshIndicator(
                  onRefresh: onRefresh!,
                  color: palette.onPrimary,
                  backgroundColor: palette.primary,
                  child: body,
                ),
        ),
        if (foot != null) foot!,
      ]),
    );
  }
}
