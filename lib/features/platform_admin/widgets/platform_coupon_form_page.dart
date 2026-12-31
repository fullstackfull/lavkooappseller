import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_coupon_ticket.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The form of a coupon: a new one, which is saved switched off, or the one that is [seen], which stays on or off as it is.
class PlatformCouponFormPage extends StatefulWidget {
  final PlatformAdminPartController part;
  final String market;
  final PlatformCoupon? seen;
  final Future<bool> Function(PlatformNewCoupon coupon) onSave;
  final VoidCallback onReadAgain;
  final VoidCallback onBack;

  const PlatformCouponFormPage({
    super.key,
    required this.part,
    required this.market,
    required this.onSave,
    required this.onReadAgain,
    required this.onBack,
    this.seen,
  });

  @override
  State<PlatformCouponFormPage> createState() => _PlatformCouponFormPageState();
}

class _PlatformCouponFormPageState extends State<PlatformCouponFormPage> {
  static const Duration _month = Duration(days: 30);

  late final PlatformCoupon? _seen = widget.seen;
  late final TextEditingController _title =
      TextEditingController(text: _seen?.title);
  late final TextEditingController _code =
      TextEditingController(text: _seen?.code);
  late final TextEditingController _discount =
      TextEditingController(text: _seen?.discount);
  late final TextEditingController _leastBasket =
      TextEditingController(text: _seen?.minPurchase);
  late final TextEditingController _mostDiscount =
      TextEditingController(text: _seen?.maxDiscount);
  late final TextEditingController _limit =
      TextEditingController(text: '${_seen?.limit ?? 1}');
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late PlatformCouponKind _kind = _seen?.isPercentage ?? true
      ? PlatformCouponKind.percentage
      : PlatformCouponKind.amount;
  late DateTime _from = DateTime.tryParse(_seen?.startDate ?? '') ?? _today;
  late DateTime _until =
      DateTime.tryParse(_seen?.expireDate ?? '') ?? _today.add(_month);

  List<TextEditingController> get _typed =>
      <TextEditingController>[_title, _code, _discount, _leastBasket, _limit];

  @override
  void dispose() {
    for (final TextEditingController field in <TextEditingController>[
      ..._typed,
      _mostDiscount
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  bool get _isStarted => _seen == null
      ? <TextEditingController>[_title, _code, _discount]
          .any((TextEditingController field) => field.text.isNotEmpty)
      : _changes(_seen).isNotEmpty;

  bool get _isComplete =>
      _typed.every(
          (TextEditingController field) => field.text.trim().isNotEmpty) &&
      (_kind == PlatformCouponKind.amount ||
          _mostDiscount.text.trim().isNotEmpty);

  static String _day(DateTime day) => day.toIso8601String().split('T').first;

  String _worth(String discount, {required bool isPercentage}) => isPercentage
      ? AmountInWords.percent(discount, language: AmountInWords.languageOf(context))
      : PlatformAdminTexts.money(discount, _seen!.currency, language: AmountInWords.languageOf(context));

  /// What the ticket shows while it is written. A new coupon's money is named by its market, not by this form.
  String get _worthAsTyped {
    final String typed =
        _discount.text.trim().isEmpty ? '—' : _discount.text.trim();

    return _kind == PlatformCouponKind.percentage
        ? AmountInWords.percent(typed, language: AmountInWords.languageOf(context))
        : PlatformAdminTexts.money(typed, _seen?.currency, language: AmountInWords.languageOf(context));
  }

  List<PlatformChange> _changes(PlatformCoupon seen) =>
      PlatformChange.among(<PlatformChange>[
        PlatformChange(
            name: getTranslated('platform_admin_coupon_title', context)!,
            before: seen.title,
            after: _title.text.trim(),
            isFigure: false),
        PlatformChange(
            name: getTranslated('coupon_code', context)!,
            before: seen.code,
            after: _code.text.trim()),
        PlatformChange(
            name: getTranslated('discount', context)!,
            before: _worth(seen.discount, isPercentage: seen.isPercentage),
            after: _worth(_discount.text.trim(),
                isPercentage: _kind == PlatformCouponKind.percentage)),
        PlatformChange(
            name: getTranslated('minimum_purchase', context)!,
            before: seen.minPurchase,
            after: _leastBasket.text.trim()),
        if (_kind == PlatformCouponKind.percentage)
          PlatformChange(
              name: getTranslated('maximum_discount', context)!,
              before: seen.maxDiscount ?? '',
              after: _mostDiscount.text.trim()),
        PlatformChange(
            name: getTranslated('platform_admin_coupon_limit', context)!,
            before: '${seen.limit ?? ''}',
            after: _limit.text.trim()),
        PlatformChange(
            name: getTranslated('platform_admin_offer_days', context)!,
            before: PlatformAdminTexts.days(
                context, seen.startDate, seen.expireDate),
            after: PlatformAdminTexts.days(context, _day(_from), _day(_until)),
            isFigure: false),
      ]);

  Future<void> _save() async {
    final PlatformCoupon? seen = _seen;
    final PlatformNewCoupon coupon = PlatformNewCoupon(
      title: _title.text,
      code: _code.text,
      kind: _kind,
      discount: _discount.text,
      leastBasket: _leastBasket.text,
      mostDiscount: _mostDiscount.text,
      limit: _limit.text,
      from: _from,
      until: _until,
    );
    final bool isDone = await carryOutPlatformAct(
      context,
      part: widget.part,
      title: _name(context),
      question:
          '${getTranslated(seen == null ? 'platform_admin_new_coupon_question' : 'platform_admin_edit_coupon_question', context)!}\n${PlatformAdminTexts.marketName(context, widget.market)}',
      changes: seen == null ? const <PlatformChange>[] : _changes(seen),
      act: () => widget.onSave(coupon),
      done: getTranslated(
          seen == null ? 'platform_admin_draft_saved' : 'platform_admin_saved',
          context)!,
    );
    if (isDone) widget.onBack();
  }

  String _name(BuildContext context) => getTranslated(
      _seen == null
          ? 'platform_admin_new_coupon'
          : 'platform_admin_edit_coupon',
      context)!;

  Widget _figure(TextEditingController field, String name, String key,
          List<String> refused,
          {String? note}) =>
      PlatformTextField(
        name: name,
        note: note,
        controller: field,
        isRequired: true,
        keyboard: const TextInputType.numberWithOptions(decimal: true),
        direction: TextDirection.ltr,
        formatters: <TextInputFormatter>[
          FilteringTextInputFormatter.allow(RegExp('[0-9.]'))
        ],
        error: PlatformAdminTexts.fieldError(context, refused, key),
        onChanged: (_) => setState(() {}),
      );

  @override
  Widget build(BuildContext context) {
    final List<String> refused =
        widget.part.refusal?.fields ?? const <String>[];

    return PlatformInsidePage(
      title: _name(context),
      note: PlatformAdminTexts.marketName(context, widget.market),
      onBack: widget.onBack,
      hasUnsaved: _isStarted,
      foot: PlatformFormFoot(
        text: getTranslated(
            _seen == null ? 'platform_admin_save_draft' : 'save', context)!,
        isBusy: widget.part.isWriting,
        onPressed: _isComplete && (_seen == null || _isStarted) ? _save : null,
      ),
      children: <Widget>[
        PlatformCouponTicket(
          title: _title.text,
          code: _code.text,
          worth: _worthAsTyped,
          isOn: _seen?.isOn ?? false,
          from: _from,
          until: _until,
        ),
        if (_seen == null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
                getTranslated('platform_admin_new_coupon_note', context)!,
                style: LavkooType.note
                    .copyWith(color: LavkooPalette.of(context).secondText)),
          ),
        const SizedBox(height: 22),
        PlatformRefusalView(part: widget.part, onReadAgain: widget.onReadAgain),
        PlatformTextField(
          name: getTranslated('platform_admin_coupon_title', context)!,
          controller: _title,
          isRequired: true,
          most: 100,
          error: PlatformAdminTexts.fieldError(context, refused, 'title'),
          onChanged: (_) => setState(() {}),
        ),
        PlatformTextField(
          name: getTranslated('coupon_code', context)!,
          controller: _code,
          isRequired: true,
          most: 15,
          direction: TextDirection.ltr,
          formatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9_-]'))
          ],
          error: PlatformAdminTexts.fieldError(context, refused, 'code'),
          onChanged: (_) => setState(() {}),
        ),
        PlatformChipRow<PlatformCouponKind>(
          selected: _kind,
          options: <PlatformChipOption<PlatformCouponKind>>[
            PlatformChipOption<PlatformCouponKind>(
                value: PlatformCouponKind.percentage,
                label: getTranslated('percentage', context)!),
            PlatformChipOption<PlatformCouponKind>(
                value: PlatformCouponKind.amount,
                label: getTranslated('amount', context)!),
          ],
          onSelected: (PlatformCouponKind kind) => setState(() => _kind = kind),
        ),
        const SizedBox(height: 16),
        _figure(
            _discount, getTranslated('discount', context)!, 'discount', refused,
            note: _kind == PlatformCouponKind.amount
                ? getTranslated('platform_admin_in_money_of_market', context)
                : null),
        _figure(_leastBasket, getTranslated('minimum_purchase', context)!,
            'min_purchase', refused,
            note: getTranslated('platform_admin_in_money_of_market', context)),
        if (_kind == PlatformCouponKind.percentage)
          _figure(_mostDiscount, getTranslated('maximum_discount', context)!,
              'max_discount', refused,
              note:
                  getTranslated('platform_admin_in_money_of_market', context)),
        PlatformTextField(
          name: getTranslated('platform_admin_coupon_limit', context)!,
          controller: _limit,
          isRequired: true,
          keyboard: TextInputType.number,
          direction: TextDirection.ltr,
          formatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly
          ],
          error: PlatformAdminTexts.fieldError(context, refused, 'limit'),
          onChanged: (_) => setState(() {}),
        ),
        LavkooTwoInARowWidget(children: <Widget>[
          PlatformDayField(
            name: getTranslated('start_date', context)!,
            day: _from,
            first: _from.isBefore(_today) ? _from : _today,
            onChosen: (DateTime day) => setState(() {
              _from = day;
              if (_until.isBefore(day)) _until = day;
            }),
          ),
          PlatformDayField(
            name: getTranslated('expire_date', context)!,
            day: _until,
            first: _from,
            onChosen: (DateTime day) => setState(() => _until = day),
          ),
        ]),
      ],
    );
  }
}
