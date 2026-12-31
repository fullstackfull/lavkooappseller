import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_changes_screen.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Whether something was written, whether it is with the shop, and what the shop said to it. It stands on every page that
/// writes, because nothing a member writes is seen before the shop has agreed.
class WhereTheChangesAreWidget extends StatelessWidget {
  const WhereTheChangesAreWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnChanges changes = desk.page!.changes;
    final LavkooPalette palette = LavkooPalette.of(context);
    final (IconData icon, Color color, String title, String? note) =
        _said(context, changes, palette);

    return LavkooCardWidget(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              Icon(icon, size: 24, color: color),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: <Widget>[
                    Text(title,
                        style: LavkooType.title.copyWith(color: palette.text)),
                    if (note != null)
                      Text(note,
                          style: LavkooType.note.copyWith(
                              height: 1.55, color: palette.secondText)),
                  ],
                ),
              ),
            ],
          ),
          if (changes.written.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            if (changes.canBeSent) ...<Widget>[
              LavkooBusyButtonWidget(
                text: getTranslated('member_send_to_the_shop', context)!,
                isBusy: desk.isBusy,
                onPressed: () async {
                  final answer = await desk.sendToTheShop();
                  if (context.mounted) tellMember(context, answer);
                },
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton(
              onPressed: () =>
                  openForMember<void>(context, const OwnChangesScreen()),
              child: Text(getTranslated('member_see_what_changes', context)!),
            ),
          ],
        ],
      ),
    );
  }

  (IconData, Color, String, String?) _said(
      BuildContext context, OwnChanges changes, LavkooPalette palette) {
    String word(String key, [DateTime? day]) => getTranslated(key, context)!
        .replaceFirst('{day}', day == null ? '' : DayNames.named(context, day));
    final String written = listed(context, changes.written);

    return switch (changes.at) {
      OwnChangesAt.draft when changes.written.isNotEmpty => (
          Icons.edit_note_rounded,
          palette.warning,
          word('member_not_sent_yet'),
          written,
        ),
      OwnChangesAt.waiting => (
          Icons.hourglass_top_rounded,
          palette.warning,
          word('member_the_shop_is_looking'),
          word('member_sent_on', changes.sentOn),
        ),
      OwnChangesAt.sentBack => (
          Icons.undo_rounded,
          palette.error,
          word('member_sent_back'),
          changes.reason ?? word('member_sent_back_note'),
        ),
      OwnChangesAt.approved => (
          Icons.check_circle_outline_rounded,
          palette.success,
          word('member_approved'),
          word('member_approved_on', changes.decidedOn),
        ),
      _ => (
          Icons.check_circle_outline_rounded,
          palette.success,
          word('member_nothing_waits'),
          word('member_nothing_waits_note'),
        ),
    };
  }
}
