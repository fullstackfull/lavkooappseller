import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The bounds within which the shop agrees beforehand, and the word of its owner on them. It closes with what became of it once it is
/// done; a refusal is said in the sheet, over what was typed.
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
        !_isAgreed) return;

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

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: getTranslated('agree_beforehand', context) ?? '',
      actions: <Widget>[
        ListenableBuilder(
          listenable: widget.controller,
          builder: (BuildContext context, _) => LavkooBusyButtonWidget(
              text: getTranslated('save', context) ?? '',
              isBusy: widget.controller.busyWith != null,
              onPressed: _save),
        ),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _percentField(
                'the_most_your_shop_pays_of_a_discount', _shopPercent),
            _percentField('the_largest_discount', _discountPercent),
            LavkooTapFieldWidget(
              label: getTranslated('until', context) ?? '',
              value: DayNames.day(context, _until),
              isRequired: true,
              icon: Icons.calendar_today_outlined,
              onTap: _chooseTheDay,
            ),
            if (_isAsked && _until == null)
              _wrong(palette, 'choose_the_last_day'),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _isAgreed,
              onChanged: (bool? isAgreed) =>
                  setState(() => _isAgreed = isAgreed ?? false),
              title: Text(
                  getTranslated('i_agree_within_these_bounds', context) ?? '',
                  style: robotoRegular.copyWith(
                      fontSize: 14, height: 1.5, color: palette.text)),
            ),
            if (_isAsked && !_isAgreed)
              _wrong(palette, 'tick_the_box_to_agree'),
            if (_refusal != null) _wrong(palette, _refusal!),
          ]),
    );
  }

  Widget _percentField(String name, TextEditingController field) =>
      LavkooFieldWidget(
        name: getTranslated(name, context) ?? '',
        isRequired: true,
        child: TextField(
          controller: field,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,2})?'))
          ],
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            suffixText: '%',
            errorText: _isAsked && _percent(field) == null
                ? getTranslated('from_1_to_100', context)
                : null,
          ),
        ),
      );

  Widget _wrong(LavkooPalette palette, String words) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
        child: Semantics(
          liveRegion: true,
          child: Text(getTranslated(words, context) ?? '',
              style: robotoRegular.copyWith(
                  fontSize: 13, height: 1.5, color: palette.error)),
        ),
      );
}
