import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_promotions_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The coupons of one market that are switched off, and writing a new one down. Switching one on is done at the panel.
class PlatformAdminCouponDraftsScreen extends StatefulWidget {
  final PlatformAdminCouponDraftsController part;

  const PlatformAdminCouponDraftsScreen({super.key, required this.part});

  @override
  State<PlatformAdminCouponDraftsScreen> createState() =>
      _PlatformAdminCouponDraftsScreenState();
}

class _PlatformAdminCouponDraftsScreenState
    extends State<PlatformAdminCouponDraftsScreen> {
  bool _isAdding = false;

  PlatformAdminCouponDraftsController get _part => widget.part;

  void _setAdding(bool isAdding) {
    _part.forgetRefusal();
    setState(() => _isAdding = isAdding);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_part, _part.session]),
        builder: (BuildContext context, _) {
          if (_isAdding && !_part.needsOneMarket) {
            return _NewCouponPage(part: _part, onBack: () => _setAdding(false));
          }

          return PlatformManagedListView<PlatformCouponDraft>(
            part: _part,
            held: _part.coupons,
            onLoad: _part.load,
            onLoadMore: _part.loadMore,
            chooseOneMarket: getTranslated(
                'platform_admin_coupon_drafts_one_market', context)!,
            nothingHere:
                getTranslated('platform_admin_no_coupon_drafts', context)!,
            above: <Widget>[
              PlatformAdminNote(
                  text: getTranslated(
                      'platform_admin_coupon_drafts_note', context)!),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _setAdding(true),
                icon: const Icon(Icons.add_rounded),
                label:
                    Text(getTranslated('platform_admin_new_coupon', context)!),
              ),
              const SizedBox(height: 12),
            ],
            tileOf: (PlatformCouponDraft coupon) => PlatformRowWidget(
              icon: Icons.local_offer_outlined,
              title: coupon.title,
              tags: <Widget>[
                PlatformAdminTag(
                  label: getTranslated('platform_admin_draft', context)!,
                  color: LavkooPalette.of(context).mutedText,
                ),
              ],
              facts: <String>[
                '${getTranslated('coupon_code', context)!}: ${coupon.code}',
                if (coupon.startDate != null && coupon.expireDate != null)
                  PlatformAdminTexts.days(
                      context, coupon.startDate!, coupon.expireDate!),
              ],
            ),
          );
        },
      );
}

class _NewCouponPage extends StatefulWidget {
  final PlatformAdminCouponDraftsController part;
  final VoidCallback onBack;

  const _NewCouponPage({required this.part, required this.onBack});

  @override
  State<_NewCouponPage> createState() => _NewCouponPageState();
}

class _NewCouponPageState extends State<_NewCouponPage> {
  static const Duration _month = Duration(days: 30);

  final TextEditingController _title = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _discount = TextEditingController();
  final TextEditingController _leastBasket = TextEditingController();
  final TextEditingController _mostDiscount = TextEditingController();
  final TextEditingController _limit = TextEditingController(text: '1');
  final DateTime _today = DateUtils.dateOnly(DateTime.now());
  PlatformCouponKind _kind = PlatformCouponKind.percentage;
  late DateTime _from = _today;
  late DateTime _until = _today.add(_month);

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

  bool get _isStarted => <TextEditingController>[_title, _code, _discount]
      .any((TextEditingController field) => field.text.isNotEmpty);

  bool get _isComplete =>
      _typed.every(
          (TextEditingController field) => field.text.trim().isNotEmpty) &&
      (_kind == PlatformCouponKind.amount ||
          _mostDiscount.text.trim().isNotEmpty);

  Future<void> _save() async {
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
      title: getTranslated('platform_admin_new_coupon', context)!,
      question:
          '${getTranslated('platform_admin_new_coupon_question', context)!}\n${PlatformAdminTexts.marketName(context, widget.part.session.market)}',
      act: () => widget.part.draft(coupon),
      done: getTranslated('platform_admin_draft_saved', context)!,
    );
    if (isDone) widget.onBack();
  }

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
    final PlatformAdminFailure? refusal = widget.part.refusal;
    final List<String> refused = refusal?.fields ?? const <String>[];

    return PlatformInsidePage(
      title: getTranslated('platform_admin_new_coupon', context)!,
      note: PlatformAdminTexts.marketName(context, widget.part.session.market),
      onBack: widget.onBack,
      hasUnsaved: _isStarted,
      foot: PlatformFormFoot(
        text: getTranslated('platform_admin_save_draft', context)!,
        isBusy: widget.part.isWriting,
        onPressed: _isComplete ? _save : null,
      ),
      children: <Widget>[
        PlatformAdminNote(
            text: getTranslated('platform_admin_new_coupon_note', context)!),
        const SizedBox(height: 14),
        if (refusal != null) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 14)
        ],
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
        PlatformDayField(
          name: getTranslated('start_date', context)!,
          day: _from,
          first: _today,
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
      ],
    );
  }
}
