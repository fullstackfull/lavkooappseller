import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/shipping_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_list_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';


class OrderWiseShippingAddScreen extends StatefulWidget {
  final ShippingModel? shipping;
  const OrderWiseShippingAddScreen({super.key, this.shipping});
  static Future<void> show(BuildContext context, {ShippingModel? shipping}) => showLavkooSheet<void>(context, (_) => OrderWiseShippingAddScreen(shipping: shipping));

  @override
  OrderWiseShippingAddScreenState createState() => OrderWiseShippingAddScreenState();
}

class OrderWiseShippingAddScreenState extends State<OrderWiseShippingAddScreen> {

  TextEditingController? _titleController ;
  TextEditingController? _durationController ;
  TextEditingController? _costController ;

  final FocusNode _resNameNode = FocusNode();
  final FocusNode _addressNode = FocusNode();
  final FocusNode _phoneNode = FocusNode();
  ShippingModel? shipping;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _durationController = TextEditingController();
    _costController = TextEditingController();
    shipping = ShippingModel();

    if (widget.shipping != null) {
      _titleController!.text = widget.shipping!.title!;
      _durationController!.text = widget.shipping!.duration!;
      _costController!.text = PriceConverter.convertAmount(widget.shipping!.cost!, context).toString();
    }
  }

  @override
  void dispose() {
    _titleController!.dispose();
    _durationController!.dispose();
    _costController!.dispose();
    super.dispose();
  }
  void callback(bool route, String error ){
    if(route){
      if(widget.shipping==null){
        showCustomSnackBarWidget(getTranslated('shipping_method_added_successfully', context)!, context, isError: false);
        Navigator.of(context).pop();
      }else{
        showCustomSnackBarWidget(getTranslated('shipping_method_update_successfully', context)!, context, isError: false);
        Navigator.of(context).pop();
      }

        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const OrderWiseShippingScreen()));

    }else{
      showCustomSnackBarWidget(error,context,  sanckBarType: SnackBarType.warning);
    }

}

  @override
  Widget build(BuildContext context) {
    final bool isUpdate = widget.shipping != null;

    return Consumer<ShippingController>(builder: (context, shipProvider, _) {
      return LavkooSheetWidget(
        title: getTranslated(isUpdate ? 'edit_shipping_way' : 'add_shipping_way', context)!,
        actions: [
          CustomButtonWidget(
            btnTxt: getTranslated(isUpdate ? 'update' : 'save', context),
            isLoading: shipProvider.isLoading,
            onTap: () => _save(shipProvider),
          ),
        ],
        child: Column(children: [
          LavkooFieldWidget(
            name: getTranslated('shipping_method_title', context)!,
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('enter_shipping_method_title', context),
              focusNode: _resNameNode,
              nextNode: _addressNode,
              controller: _titleController,
              textInputType: TextInputType.text,
              textInputAction: TextInputAction.next,
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('duration', context)!,
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('duration_example', context),
              focusNode: _addressNode,
              nextNode: _phoneNode,
              controller: _durationController,
              textInputType: TextInputType.streetAddress,
              textInputAction: TextInputAction.next,
            ),
          ),
          LavkooFieldWidget(
            name: '${getTranslated('cost', context)} (${PriceConverter.currencyMark(context)})',
            isRequired: true,
            margin: EdgeInsets.zero,
            child: CustomTextFieldWidget(
              border: true,
              hintText: '25',
              controller: _costController,
              focusNode: _phoneNode,
              textInputAction: TextInputAction.done,
              textInputType: TextInputType.number,
              isAmount: true,
            ),
          ),
        ]),
      );
    });
  }

  void _save(ShippingController shipProvider) {
    final String title = _titleController!.text.trim();
    final String cost = _costController!.text.trim();
    final String duration = _durationController!.text.trim();

    if (title.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_title', context), context, sanckBarType: SnackBarType.warning);
    } else if (cost.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_cost', context), context, sanckBarType: SnackBarType.warning);
    } else if (duration.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_duration', context), context, sanckBarType: SnackBarType.warning);
    } else {
      shipping!.title = title;
      shipping!.cost = PriceConverter.systemCurrencyToDefaultCurrency(double.parse(cost), context);
      shipping!.duration = duration;

      if (widget.shipping == null) {
        shipProvider.addShippingMethod(shipping, callback);
      } else {
        shipProvider.updateShippingMethod(
            shipping!.title, shipping!.duration, shipping!.cost, widget.shipping!.id, callback);
      }
    }
  }
}
