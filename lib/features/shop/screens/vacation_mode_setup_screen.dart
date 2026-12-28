import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_leaves_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/vacation_model.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/door_of_the_shop.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/door_sign_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The days on which nobody is in the shop, written as the sign its customers will read at the door.
class VacationModeScreen extends StatefulWidget {
  const VacationModeScreen({super.key});

  @override
  VacationModeScreenState createState() => VacationModeScreenState();
}

class VacationModeScreenState extends State<VacationModeScreen> {
  static const int _longest = 100;

  final TextEditingController _vacationNoteController = TextEditingController();
  late final ShopController _shops = context.read<ShopController>();

  bool _isToldOff = false;

  @override
  void initState() {
    super.initState();
    _openAsKept();
    _vacationNoteController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _vacationNoteController.dispose();
    super.dispose();
  }

  void _openAsKept() {
    _shops.setVacationData(_shops.shopModel);
    final VacationModel? kept = _shops.vacationModel;

    _shops.setVacationDurationType(kept?.vacationDurationType ?? 'one_day',
        isUpdate: false);
    if (kept?.vacationDurationType == 'one_day' &&
        kept?.vacationStartDate == null) {
      _shops.set24HourVacation();
    }
    _vacationNoteController.text = kept?.vacationNote ?? '';
    _isToldOff = false;
  }

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();
    final VacationModel? days = shops.vacationModel;
    final bool isAway = days?.vacationStatus ?? false;
    final int length = _vacationNoteController.text.length;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('vacation_mode_setup', context)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Door(
                isAway: isAway,
                days: _asRead(context, shops),
                message: _vacationNoteController.text.trim(),
              ),
              const SizedBox(height: 18),
              LavkooSwitchFieldWidget(
                isStrong: true,
                title: getTranslated('vacation_mode', context)!,
                note: getTranslated('if_you_turn_on_your', context),
                value: isAway,
                onChanged: (_) => shops.setVacationStatus(),
              ),
              const SizedBox(height: 10),
              LavkooFieldWidget(
                name: getTranslated('vacation_duration_type', context)!,
                child: LavkooSegmentsWidget<String>(
                  segments: <String, String>{
                    'one_day': getTranslated('24_hours', context)!,
                    'until_change': getTranslated('until_i_change', context)!,
                    'custom': getTranslated('custom', context)!,
                  },
                  chosen: shops.vacationDurationType,
                  onChosen: (String type) {
                    shops.setVacationDurationType(type);
                    if (type == 'one_day') {
                      shops.set24HourVacation(isUpdate: true);
                    }
                  },
                ),
              ),
              LavkooGrowWidget(
                child: shops.vacationDurationType == 'until_change'
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 22),
                        child: LavkooLeavesWidget(
                          from: _from,
                          to: _to,
                          isWithHour: true,
                          fromFault:
                              _isToldOff ? _faultOfTheStart(context) : null,
                          toFault: _isToldOff ? _faultOfTheEnd(context) : null,
                          onFrom: () => _pick('start', _from),
                          onTo: () => _pick('end', _to),
                        ),
                      ),
              ),
              LavkooFieldWidget(
                name: getTranslated('vacation_note', context)!,
                fault: length > _longest
                    ? getTranslated('vacation_note_is_too_large', context)
                    : null,
                trailing: Text('$length/$_longest',
                    style: LavkooType.note.copyWith(
                        color: length > _longest
                            ? LavkooPalette.of(context).error
                            : LavkooPalette.of(context).mutedText)),
                child: CustomTextFieldWidget(
                  border: true,
                  maxLine: 3,
                  textInputType: TextInputType.text,
                  controller: _vacationNoteController,
                  hintText: getTranslated('type_your_note', context),
                ),
              ),
            ]),
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        OutlinedButton(
            onPressed: () => setState(_openAsKept),
            child: Text(getTranslated('reset', context)!)),
        CustomButtonWidget(
          isLoading: shops.isLoading,
          btnTxt: getTranslated('save', context),
          onTap: () => _save(context, shops),
        ),
      ]),
    );
  }

  DateTime? get _from =>
      DateTime.tryParse(_shops.vacationModel?.vacationStartDate ?? '');

  DateTime? get _to =>
      DateTime.tryParse(_shops.vacationModel?.vacationEndDate ?? '');

  bool get _isBetweenTwoDays => _shops.vacationDurationType != 'until_change';

  void _pick(String which, DateTime? day) => _shops.selectDateTime(
      which, _shops.vacationDurationType == 'one_day', context,
      dateTime: day);

  String? _faultOfTheStart(BuildContext context) =>
      _from == null ? getTranslated('start_date_is_required', context) : null;

  String? _faultOfTheEnd(BuildContext context) {
    final DateTime? from = _from;
    final DateTime? to = _to;
    if (to == null) return getTranslated('end_date_is_required', context);

    return from != null && to.isBefore(from)
        ? getTranslated('end_date_should_not_before_start_date', context)
        : null;
  }

  /// The days as they stand on the sign.
  String _asRead(BuildContext context, ShopController shops) {
    final DateTime? to = _to;
    if (!_isBetweenTwoDays || to == null) {
      return getTranslated('until_we_open_again', context)!;
    }

    return '${getTranslated('back_on', context)} '
        '${lavkooApart(DayNames.day(context, to).replaceAll(' ', '\u00A0'))}\n'
        '${DayNames.hour(context, to)}';
  }

  void _save(BuildContext context, ShopController shops) {
    final bool isUnfinished = _vacationNoteController.text.length > _longest ||
        (_isBetweenTwoDays &&
            (_faultOfTheStart(context) ?? _faultOfTheEnd(context)) != null);
    setState(() => _isToldOff = isUnfinished);
    if (isUnfinished) return;

    shops.shopVacation(
      context,
      VacationModel(
        vacationStatus: shops.vacationModel?.vacationStatus,
        vacationNote: _vacationNoteController.text,
        vacationDurationType: shops.vacationDurationType,
        vacationEndDate: shops.vacationModel?.vacationEndDate,
        vacationStartDate: shops.vacationModel?.vacationStartDate,
      ),
    );
  }
}

/// The door as a customer finds it: its sign, and beside it what is said to him.
class _Door extends StatelessWidget {
  const _Door(
      {required this.isAway, required this.days, required this.message});

  final bool isAway;
  final String days;
  final String message;

  @override
  Widget build(BuildContext context) {
    const LavkooPalette palette = LavkooPalette.dark;

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
      litBy: isAway,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        children: <Widget>[
          DoorSignWidget(door: isAway ? ShopDoor.away : ShopDoor.open),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: LavkooGrowWidget(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(getTranslated('what_customers_read', context)!,
                        style: LavkooType.note
                            .copyWith(color: palette.secondText)),
                    const SizedBox(height: 2),
                    Text(
                        isAway
                            ? days
                            : getTranslated('customers_can_order', context)!,
                        style:
                            LavkooType.words(17, FontWeight.w800, palette.text)
                                .copyWith(height: 1.45)),
                    if (isAway && message.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(lavkooQuotesApart('«$message»'),
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: LavkooType.words(
                                    15, FontWeight.w400, palette.secondText)
                                .copyWith(height: 1.55)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
