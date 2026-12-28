import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/vacation_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class VacationModeScreen extends StatefulWidget {
  const VacationModeScreen({super.key});

  @override
  VacationModeScreenState createState() => VacationModeScreenState();
}

class VacationModeScreenState extends State<VacationModeScreen> {

  final FocusNode _vacationNoteFocus = FocusNode();

  final TextEditingController _vacationNoteController = TextEditingController();

  ShopController shopController =  Provider.of<ShopController>(Get.context!, listen: false);

  void setVacationNote() {
    _vacationNoteController.text =  Provider.of<ShopController>(context, listen: false).vacationModel?.vacationNote ?? '';
  }

  @override
  void initState() {
    super.initState();
    shopController.setVacationDurationType(shopController.vacationModel?.vacationDurationType ??  'one_day', isUpdate: false);
    if(shopController.vacationModel?.vacationDurationType == null) {
      shopController.set24HourVacation(isUpdate: false);
    }
    setVacationNote();
    _vacationNoteController.addListener(_updateLength);
  }

  void _updateLength() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopController>(builder: (context, shopController, _) {
      final int length = _vacationNoteController.text.length;
      final LavkooPalette palette = LavkooPalette.of(context);

      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('vacation_mode_setup', context)),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
          LavkooRowsWidget(margin: const EdgeInsets.only(bottom: 12), children: [
            LavkooSwitchRowWidget(
              icon: Icons.beach_access_outlined,
              title: getTranslated('vacation_mode', context)!,
              note: getTranslated('if_you_turn_on_your', context),
              value: shopController.vacationModel?.vacationStatus ?? false,
              onChanged: (_) => shopController.setVacationStatus(),
            ),
          ]),
          LavkooGroupWidget(
            title: getTranslated('vacation_duration_type', context)!,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              LavkooChoicesWidget<String>(
                padding: EdgeInsets.zero,
                choices: <String, String>{
                  'one_day': getTranslated('24_hours', context)!,
                  'until_change': getTranslated('until_i_change', context)!,
                  'custom': getTranslated('custom', context)!,
                },
                chosen: shopController.vacationDurationType,
                onChosen: (value) {
                  shopController.setVacationDurationType(value);
                  if (value == 'one_day') {
                    shopController.set24HourVacation();
                  }
                },
              ),
              if (shopController.vacationDurationType != 'until_change') ...[
                const SizedBox(height: 18),
                LavkooFieldWidget(
                  name: getTranslated('start_date', context)!,
                  child: LavkooPickWidget(
                    hint: getTranslated('select_date', context)!,
                    value: DayNames.dayAndHour(
                        context, shopController.startDateTime ?? shopController.vacationModel?.vacationStartDate),
                    onTap: () => shopController.selectDateTime("start", shopController.vacationDurationType == 'one_day', context, dateTime: DateTime.tryParse(shopController.vacationModel?.vacationStartDate ?? '')),
                  ),
                ),
                LavkooFieldWidget(
                  name: getTranslated('end_date', context)!,
                  margin: EdgeInsets.zero,
                  child: LavkooPickWidget(
                    hint: getTranslated('select_date', context)!,
                    value: DayNames.dayAndHour(
                        context, shopController.endDateTime ?? shopController.vacationModel?.vacationEndDate),
                    onTap: () => shopController.selectDateTime("end", shopController.vacationDurationType == 'one_day', context, dateTime: DateTime.tryParse(shopController.vacationModel?.vacationEndDate ?? '')),
                  ),
                ),
              ],
            ]),
          ),
          LavkooFieldWidget(
            name: getTranslated('vacation_note', context)!,
            trailing: Text('$length/100',
                style: robotoRegular.copyWith(
                    fontSize: 12.5, color: length > 100 ? palette.error : palette.mutedText)),
            child: CustomTextFieldWidget(
              border: true,
              maxLine: 3,
              textInputType: TextInputType.text,
              focusNode: _vacationNoteFocus,
              controller: _vacationNoteController,
              hintText: getTranslated('type_your_note', context),
            ),
          ),
        ]),
        bottomNavigationBar: LavkooBottomBarWidget(children: [
          CustomButtonWidget(
            backgroundColor: palette.mutedText,
            btnTxt: getTranslated('reset', context),
            onTap: () {
              setVacationNote();
              shopController.setVacationData(shopController.shopModel, isUpdate: true);
            },
          ),
          CustomButtonWidget(
            isLoading: shopController.isLoading,
            btnTxt: getTranslated('save', context),
            onTap: () => _save(context, shopController),
          ),
        ]),
      );
    });
  }

  void _save(BuildContext context, ShopController shopProvider) {
    if(_vacationNoteController.text.length > 100) {
      showCustomSnackBarWidget(getTranslated('vacation_note_is_too_large', context), context, sanckBarType: SnackBarType.warning);
    } else if ((shopProvider.vacationDurationType == 'one_day' || shopProvider.vacationDurationType == 'custom') && (shopController.vacationModel?.vacationStartDate == null)) {
      showCustomSnackBarWidget(getTranslated('start_date_is_required', context), context, sanckBarType: SnackBarType.warning);
    }  else if ((shopProvider.vacationDurationType == 'one_day' || shopProvider.vacationDurationType == 'custom') && (shopController.vacationModel?.vacationEndDate == null)) {
      showCustomSnackBarWidget(getTranslated('end_date_is_required', context), context, sanckBarType: SnackBarType.warning);
    } else if (shopController.startDateTime != null && shopController.endDateTime != null && shopController.endDateTime!.isBefore(shopController.startDateTime!)) {
      showCustomSnackBarWidget(getTranslated('end_date_should_not_before_start_date', context), context, sanckBarType: SnackBarType.warning);
    } else{
      shopController.shopVacation(
        context,
        VacationModel(
          vacationStatus: shopController.vacationModel?.vacationStatus,
          vacationNote: _vacationNoteController.text,
          vacationDurationType: shopController.vacationDurationType,
          vacationEndDate: shopController.vacationModel?.vacationEndDate,
          vacationStartDate: shopController.vacationModel?.vacationStartDate
        )
      );

    }
  }
}


class TitledBorder extends StatelessWidget {
  final Widget content;
  final String title;
  final bool isRequired;
  final Color? borderColor;
  const TitledBorder({super.key, required this.content, required this.title, this.isRequired = true, this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(color: borderColor ?? Theme.of(context).hintColor, width: 1.5),
          ),
          child: content,
        ),


        PositionedDirectional(
          start: 15,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
            decoration: BoxDecoration(color: Theme.of(context).cardColor),
            child: RichText(
              text: TextSpan(
                style: DefaultTextStyle.of(context).style.copyWith(
                  color: Theme.of(context).textTheme.titleLarge?.color,
                  fontSize: Dimensions.fontSizeDefault,
                ),
                children: <InlineSpan>[
                  TextSpan(text: title),
                  if(isRequired)
                  TextSpan(
                    text: getTranslated(' *', context) ?? getTranslated('*', context),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ),
              textAlign: TextAlign.justify,
            ),
          ),
        ),

      ],
    );
  }
}
