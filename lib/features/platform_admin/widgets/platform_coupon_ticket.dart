import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_life_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A coupon of the platform as the ticket a customer holds: what it takes off on the part that is torn away, its code
/// as it is typed at the till, and its days as a thread. It shines only while it is on.
class PlatformCouponTicket extends StatelessWidget {
  const PlatformCouponTicket({
    super.key,
    required this.title,
    required this.code,
    this.worth,
    this.from,
    this.until,
    this.isOn = false,
    this.facts = const <String>[],
    this.below = const <Widget>[],
  });

  final String title;
  final String code;

  /// As the server wrote it, or as it stands in the form. None where the list does not tell it.
  final String? worth;
  final DateTime? from;
  final DateTime? until;
  final bool isOn;
  final List<String> facts;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooTicketWidget(
      stub: 104,
      isLit: isOn,
      worth: _worth(context),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
                title.trim().isEmpty
                    ? getTranslated('platform_admin_coupon_title', context)!
                    : title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.words(16, FontWeight.w800,
                    title.trim().isEmpty ? palette.mutedText : palette.text)),
            const SizedBox(height: 8),
            _code(context),
            for (final String fact in facts)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(fact,
                    style: LavkooType.note.copyWith(color: palette.secondText)),
              ),
            if (from != null && until != null) ...<Widget>[
              const SizedBox(height: 10),
              LavkooLifeWidget(from: from, to: until, isQuiet: !isOn),
            ],
            ...below,
          ]),
    );
  }

  Widget _worth(BuildContext context) {
    final LavkooPalette palette =
        isOn ? LavkooPalette.dark : LavkooPalette.of(context);
    final String? worth = this.worth;
    if (worth == null) {
      return LavkooStampWidget(
          words: getTranslated('platform_admin_draft', context)!,
          icon: Icons.edit_note_rounded,
          color: palette.warning,
          size: 78);
    }

    return LavkooFigureText(worth,
        size: 28,
        weight: 300,
        color: worth.trim().length < 2 ? palette.mutedText : palette.text,
        markColor: palette.badge,
        align: TextAlign.center);
  }

  Widget _code(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: palette.fill, borderRadius: BorderRadius.circular(8)),
        child: Text(code.trim().isEmpty ? '— — — —' : code,
            textDirection: TextDirection.ltr,
            semanticsLabel: '${getTranslated('coupon_code', context)!}: $code',
            style: LavkooType.words(14, FontWeight.w700, palette.text)
                .copyWith(letterSpacing: 1.2)),
      ),
    );
  }
}
