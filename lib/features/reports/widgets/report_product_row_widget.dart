import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/sellers_podium_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A product in a report: its picture, its whole name, what it costs or brought, and what else is counted
/// of it.
class ReportProductRowWidget extends StatelessWidget {
  const ReportProductRowWidget({
    super.key,
    required this.picture,
    required this.name,
    required this.figure,
    this.facts = const <String, String>{},
    this.trailing,
  });

  /// The name of the file, as the server has it.
  final String? picture;
  final String name;
  final String figure;

  /// By the word that says what is counted.
  final Map<String, String> facts;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        child: Row(spacing: 14, children: <Widget>[
          LavkooPhotoWidget.arched(
              url: SellersPodiumWidget.pictureOf(context, picture), size: 62),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LavkooProductNameWidget(name: name, maxLines: 4),
                  const SizedBox(height: 4),
                  Wrap(
                      spacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        LavkooFigureText(figure,
                            size: 16,
                            color: palette.text,
                            markColor: palette.accent),
                        for (final MapEntry<String, String> fact
                            in facts.entries)
                          Text.rich(
                            TextSpan(
                              text: '${getTranslated(fact.key, context)}  ',
                              children: <InlineSpan>[
                                lavkooFigureSpan(fact.value,
                                    size: 15, color: palette.text)
                              ],
                            ),
                            style: LavkooType.note
                                .copyWith(color: palette.mutedText),
                          ),
                      ]),
                ]),
          ),
          if (trailing != null) trailing!,
        ]),
      ),
    );
  }
}
