import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/features/statement/domain/models/statement_models.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The account itself, before any choice narrows its lines: what can be taken out of it today and the
/// parts it is made of. An account of several currencies is shown one currency at a time.
class StatementAccountWidget extends StatelessWidget {
  const StatementAccountWidget({
    super.key,
    required this.summary,
    required this.currency,
    required this.onCurrency,
    required this.onExport,
    this.isExporting = false,
  });

  final StatementSummaryModel summary;

  /// The one that is looked at, where the account has several.
  final String? currency;
  final ValueChanged<String> onCurrency;
  final VoidCallback onExport;
  final bool isExporting;

  Map<String, double?> get _parts {
    final StatementCurrencyFiguresModel? own = summary.bucketsByCurrency
        .where((StatementCurrencyFiguresModel group) =>
            group.currencyCode == currency)
        .firstOrNull;
    if (summary.totalsRefused) return own?.figures ?? <String, double?>{};

    return <String, double?>{
      'withdrawable': summary.withdrawable,
      'available': summary.available,
      'pending': summary.pending,
      'reserved': summary.reserved,
      'paid': summary.paid,
      'balance': summary.balance,
    };
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, double?> parts = _parts;
    final String leading =
        parts['withdrawable'] == null ? 'balance' : 'withdrawable';
    final String? why = summary.totalsRefusedBecause;

    return LavkooStageWidget(
      litBy: currency,
      buttons: <Widget>[
        isExporting
            ? const SizedBox.square(
                dimension: 46,
                child: Center(child: LavkooRingsWidget(width: 30)))
            : LavkooRoundButtonWidget(
                icon: Icons.download_outlined,
                label: getTranslated('download_csv', context)!,
                onTap: onExport),
      ],
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooStageNameWidget(getTranslated(
                leading == 'balance' ? 'balance' : 'withdrawable_balance',
                context)!),
            const SizedBox(height: 14),
            if (summary.bucketsByCurrency.length > 1) ...<Widget>[
              LavkooSegmentsWidget<String>(
                isWide: false,
                segments: <String, String>{
                  for (final StatementCurrencyFiguresModel group
                      in summary.bucketsByCurrency)
                    group.currencyCode: group.currencyCode,
                },
                chosen: currency,
                onChosen: onCurrency,
              ),
              const SizedBox(height: 16),
            ],
            LavkooCountWidget(_figure(context, parts[leading]),
                size: 48, markColor: palette.accent),
            const SizedBox(height: 18),
            LavkooTwoInARowWidget(children: <Widget>[
              for (final String part in const <String>[
                'available',
                'pending',
                'reserved',
                'paid',
              ])
                if (parts.containsKey(part)) _part(context, part, parts[part]),
            ]),
            if (leading != 'balance' && parts.containsKey('balance')) ...[
              const LavkooDottedLineWidget(),
              LavkooFactWidget(
                  name: getTranslated('balance', context)!,
                  value: _figure(context, parts['balance']),
                  isStrong: true),
            ],
            if (why != null) ...<Widget>[
              const SizedBox(height: 14),
              Text(getTranslated(why, context) ?? why,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ],
          ],
        );
      }),
    );
  }

  Widget _part(BuildContext context, String name, double? amount) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(getTranslated(name, context)!,
            style: LavkooType.note.copyWith(color: palette.secondText)),
        const SizedBox(height: 2),
        LavkooFigureText(_figure(context, amount),
            size: 18, color: palette.text, markColor: palette.accent),
      ],
    );
  }

  /// A figure in its own currency where the account has several; one the server did not give is a dash.
  String _figure(BuildContext context, double? amount) {
    if (amount == null) return '—';
    final String written = summary.totalsRefused
        ? PriceConverter.amountOfCurrency(context, amount, currency!)
        : PriceConverter.convertPrice(context, amount);

    return amount < 0 ? '\u2066$written\u2069' : written;
  }
}
