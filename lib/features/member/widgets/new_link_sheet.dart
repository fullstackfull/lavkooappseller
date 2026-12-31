import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_figures.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Which page a new link opens. The server offers them, and only those it offers can be chosen.
class NewLinkSheet extends StatefulWidget {
  const NewLinkSheet({super.key});

  @override
  State<NewLinkSheet> createState() => _NewLinkSheetState();
}

class _NewLinkSheetState extends State<NewLinkSheet> {
  String? _opens;

  Future<void> _make(MemberController desk) async {
    final MemberAnswer answer = await desk.makeLink(_opens!);
    if (!mounted) return;
    tellMember(context, answer);
    if (answer.isTaken) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: getTranslated('member_new_link', context)!,
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated('member_make_the_link', context)!,
          isBusy: desk.isBusy,
          onPressed: _opens == null ? null : () => _make(desk),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated('member_new_link_note', context)!,
              style: LavkooType.note
                  .copyWith(height: 1.55, color: palette.secondText)),
          const SizedBox(height: 16),
          for (final OwnLinkChoices choice
              in desk.links?.choices ?? const <OwnLinkChoices>[])
            LavkooRowsWidget(
              title: choice.name,
              children: <Widget>[
                for (final MapEntry<String, String> page
                    in choice.pages.entries)
                  Semantics(
                    selected: page.key == _opens,
                    child: LavkooRowWidget(
                      title: page.value,
                      trailing: Icon(
                          page.key == _opens
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          size: 22,
                          color: page.key == _opens
                              ? palette.accent
                              : palette.mutedText),
                      onTap: () => setState(() => _opens = page.key),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
