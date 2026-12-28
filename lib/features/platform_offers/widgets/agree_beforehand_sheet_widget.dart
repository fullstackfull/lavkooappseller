import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_check_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/clause_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/hundred_sold_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The three clauses being filled: what they come to is drawn on a hundred of the shop's sales while one types, and the account holder
/// gives his word under them. It closes with what became of it once it is done; a refusal is said over the button.
class AgreeBeforehandSheetWidget extends StatefulWidget {
  const AgreeBeforehandSheetWidget(
      {super.key, required this.controller, this.agreed});

  final PlatformOffersController controller;

  /// What the shop agreed to already, to begin from.
  final StandingAgreementModel? agreed;

  @override
  State<AgreeBeforehandSheetWidget> createState() =>
      _AgreeBeforehandSheetWidgetState();
}

class _AgreeBeforehandSheetWidgetState
    extends State<AgreeBeforehandSheetWidget> {
  late final TextEditingController _shopPercent =
      TextEditingController(text: _typed(widget.agreed?.shopPercentUpTo));
  late final TextEditingController _discountPercent =
      TextEditingController(text: _typed(widget.agreed?.discountPercentUpTo));
  late DateTime? _until = DayNames.dateOnly(widget.agreed?.until);
  bool _isAgreed = false;
  bool _isAsked = false;
  String? _refusal;

  static String _typed(double? percent) =>
      percent == null ? '' : plainNumber(percent);

  @override
  void dispose() {
    _shopPercent.dispose();
    _discountPercent.dispose();
    super.dispose();
  }

  double? _percent(TextEditingController field) {
    final double? percent = double.tryParse(field.text);

    return percent != null && percent >= 1 && percent <= 100 ? percent : null;
  }

  Future<void> _save() async {
    setState(() {
      _isAsked = true;
      _refusal = null;
    });
    final double? shopPercent = _percent(_shopPercent);
    final double? discountPercent = _percent(_discountPercent);
    final DateTime? until = _until;
    if (shopPercent == null ||
        discountPercent == null ||
        until == null ||
        !_isAgreed) {
      return;
    }

    final OfferOutcome outcome = await widget.controller.agreeBeforehand(
        shopPercentUpTo: shopPercent,
        discountPercentUpTo: discountPercent,
        until: until);
    if (!mounted) return;
    if (outcome.isDone) {
      Navigator.pop(context, outcome);
    } else {
      setState(() => _refusal = outcome.words);
    }
  }

  Future<void> _chooseTheDay() async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime last = DateTime(today.year + 1, today.month, today.day);
    final DateTime? until = _until;
    final DateTime? chosen = await pickLavkooDay(
      context,
      day: until == null || until.isBefore(today) || until.isAfter(last)
          ? today
          : until,
      first: today,
      last: last,
    );
    if (chosen != null && mounted) setState(() => _until = chosen);
  }

  String _said(String key) => getTranslated(key, context) ?? '';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double? shopPercent = _percent(_shopPercent);
    final double? discountPercent = _percent(_discountPercent);

    return LavkooSheetWidget(
      title: _said('agree_beforehand'),
      above: _refusal == null
          ? null
          : Text(getTranslated(_refusal!, context) ?? '',
              style: LavkooType.small.copyWith(color: palette.error)),
      actions: <Widget>[
        ListenableBuilder(
          listenable: widget.controller,
          builder: (BuildContext context, _) => LavkooBusyButtonWidget(
              text: _said('save'),
              isBusy: widget.controller.busyWith != null,
              onPressed: _save),
        ),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (shopPercent != null && discountPercent != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: HundredSoldWidget(
                    discountPercent: discountPercent,
                    shopPercent: shopPercent,
                    isShopPaying: true),
              ),
            _percentClause(
                1, 'the_most_your_shop_pays_of_a_discount', _shopPercent),
            _percentClause(2, 'the_largest_discount', _discountPercent),
            ClauseWidget(
              number: 3,
              words: _said('offer_agreement_last_day'),
              fault: _isAsked && _until == null
                  ? _said('choose_the_last_day')
                  : null,
              isUnder: true,
              child: LavkooPickWidget(
                icon: Icons.calendar_today_outlined,
                hint: _said('select_date'),
                value: _until == null ? null : DayNames.day(context, _until),
                onTap: _chooseTheDay,
              ),
            ),
            const LavkooDottedLineWidget(height: 25),
            _hand(palette),
          ]),
    );
  }

  Widget _percentClause(
          int number, String words, TextEditingController field) =>
      ClauseWidget(
        number: number,
        words: _said(words),
        fault:
            _isAsked && _percent(field) == null ? _said('from_1_to_100') : null,
        child: SizedBox(
          width: 118,
          child: TextField(
            controller: field,
            textAlign: TextAlign.center,
            style: LavkooType.figure(24,
                weight: 400, color: LavkooPalette.of(context).text),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,2})?'))
            ],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              suffixText: '%',
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              hintText: '0',
              enabledBorder: _isAsked && _percent(field) == null
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(LavkooShape.input),
                      borderSide:
                          BorderSide(color: LavkooPalette.of(context).error))
                  : null,
            ),
          ),
        ),
      );

  /// The word of the account holder, given with his own hand.
  Widget _hand(LavkooPalette palette) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LavkooPressWidget(
            onTap: () => setState(() => _isAgreed = !_isAgreed),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: <Widget>[
                  LavkooCheckWidget(
                      isTicked: _isAgreed,
                      onTick: (bool isAgreed) =>
                          setState(() => _isAgreed = isAgreed)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_said('i_agree_within_these_bounds'),
                          style: LavkooType.words(
                                  14.5, FontWeight.w600, palette.text)
                              .copyWith(height: 1.5)),
                    ),
                  ),
                ]),
          ),
          if (_isAsked && !_isAgreed)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 14, top: 4),
                child: Text(_said('tick_the_box_to_agree'),
                    style: LavkooType.small.copyWith(color: palette.error)),
              ),
            ),
        ],
      );
}
