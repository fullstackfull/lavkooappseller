
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_body.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_info_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class AddNewDeliveryManScreen extends StatefulWidget {
  final DeliveryMan? deliveryMan;
  const AddNewDeliveryManScreen({super.key, this.deliveryMan});

  @override
  State<AddNewDeliveryManScreen> createState() => _AddNewDeliveryManScreenState();
}

class _AddNewDeliveryManScreenState extends State<AddNewDeliveryManScreen> with TickerProviderStateMixin{
  TabController? _tabController;
  int selectedIndex = 0;

  void _loadData(){
    if(widget.deliveryMan != null){
      Provider.of<DeliveryManController>(context, listen: false).firstNameController.text = widget.deliveryMan?.fName ?? '';
      Provider.of<DeliveryManController>(context, listen: false).lastNameController.text = widget.deliveryMan?.lName ?? '';
      Provider.of<DeliveryManController>(context, listen: false).emailController.text = widget.deliveryMan?.email ?? '';
      Provider.of<DeliveryManController>(context, listen: false).phoneController.text = widget.deliveryMan?.phone ?? '';
      Provider.of<DeliveryManController>(context, listen: false).addressController.text = widget.deliveryMan?.address ?? '';
      Provider.of<DeliveryManController>(context, listen: false).identityNumber.text = widget.deliveryMan?.identityNumber ?? '';
      Provider.of<DeliveryManController>(context, listen: false).passwordController.text = '';
      Provider.of<DeliveryManController>(context, listen: false).confirmPasswordController.text = '';
    }
    else{
      Provider.of<DeliveryManController>(context, listen: false).firstNameController.clear();
      Provider.of<DeliveryManController>(context, listen: false).lastNameController.clear();
      Provider.of<DeliveryManController>(context, listen: false).emailController.clear();
      Provider.of<DeliveryManController>(context, listen: false).phoneController.clear();
      Provider.of<DeliveryManController>(context, listen: false).addressController.clear();
      Provider.of<DeliveryManController>(context, listen: false).identityNumber.clear();
    }
  }


  @override
  void initState() {
    super.initState();
    Provider.of<DeliveryManController>(context, listen: false).setIndexForTabBar(1, isNotify: false);
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    if (Provider.of<AuthController>(context, listen: false).showPassView) {
      Provider.of<AuthController>(context, listen: false).showHidePass(isUpdate: false);
    }


    _tabController?.addListener((){
      switch (_tabController!.index){
        case 0:
          Provider.of<DeliveryManController>(context, listen: false).setIndexForTabBar(1, isNotify: true);
          break;
        case 1:
          Provider.of<DeliveryManController>(context, listen: false).setIndexForTabBar(0, isNotify: true);
          break;
      }
    });


    _loadData();

  }


  void _next(DeliveryManController deliveryManProvider) {
    if(deliveryManProvider.firstNameController.text.trim().isEmpty){
      showCustomSnackBarWidget(getTranslated('first_name_is_required', context), context);
    }else if(deliveryManProvider.lastNameController.text.trim().isEmpty){
      showCustomSnackBarWidget(getTranslated('last_name_is_required', context), context);
    }else if(deliveryManProvider.emailController.text.trim().isEmpty){
      showCustomSnackBarWidget(getTranslated('email_is_required', context), context);
    }
    else if (EmailChecker.isNotValid(deliveryManProvider.emailController.text.trim())) {
      showCustomSnackBarWidget(getTranslated('email_is_ot_valid', context), context);
    }else if(deliveryManProvider.phoneController.text.trim().isEmpty){
      showCustomSnackBarWidget(getTranslated('phone_is_required', context), context);
    }
    else if(deliveryManProvider.phoneController.text.trim().length < 8){
      showCustomSnackBarWidget(getTranslated('phone_number_is_not_valid', context), context);
    }
    else if(deliveryManProvider.profileImage == null && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('profile_image_is_required', context), context);
    }
    else if(deliveryManProvider.identityType == null){
      showCustomSnackBarWidget(getTranslated('select_identity_type', context), context);
    }else if(deliveryManProvider.identityNumber.text.trim().isEmpty){
      showCustomSnackBarWidget(getTranslated('identity_number_is_required', context), context);
    }else if(deliveryManProvider.identityImages.isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('identity_image_is_required', context), context);
    }
    else{
      _tabController!.animateTo((_tabController!.index + 1) % 2);
      selectedIndex = _tabController!.index + 1;
      deliveryManProvider.setIndexForTabBar(selectedIndex);
    }
  }

  void _submit(DeliveryManController deliveryManProvider, AuthController authController) {
    if(deliveryManProvider.firstNameController.text.trim().isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('first_name_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(deliveryManProvider.lastNameController.text.trim().isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('last_name_is_required', context), context,sanckBarType: SnackBarType.warning);
    }else if(deliveryManProvider.emailController.text.trim().isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('email_is_required', context), context, sanckBarType: SnackBarType.warning);
    }
    else if (EmailChecker.isNotValid(deliveryManProvider.emailController.text.trim()) && widget.deliveryMan == null) {
      showCustomSnackBarWidget(getTranslated('email_is_ot_valid', context), context, sanckBarType: SnackBarType.warning);
    }else if(deliveryManProvider.phoneController.text.trim().isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('phone_is_required', context), context, sanckBarType: SnackBarType.warning);
    }
    else if(deliveryManProvider.phoneController.text.trim().length<8){
      showCustomSnackBarWidget(getTranslated('phone_number_is_not_valid', context), context, sanckBarType: SnackBarType.warning);
    }else if(deliveryManProvider.passwordController.text.trim().isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('password_is_required', context), context, sanckBarType: SnackBarType.warning);
    }
    else if(deliveryManProvider.passwordController.text.trim().length<8 && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('password_minimum_length_is_6', context), context, sanckBarType: SnackBarType.warning);
    }
    else if(deliveryManProvider.confirmPasswordController.text.trim().isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('confirm_password_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(deliveryManProvider.passwordController.text.trim() != deliveryManProvider.confirmPasswordController.text.trim()){
      showCustomSnackBarWidget(getTranslated('password_is_mismatch', context), context , sanckBarType: SnackBarType.warning);
    } else if (deliveryManProvider.passwordController.text.trim().isNotEmpty && !authController.isPasswordValid()) {
      showCustomSnackBarWidget(getTranslated('enter_valid_password', context), context, sanckBarType: SnackBarType.warning);
    } else if(deliveryManProvider.identityType == null){
      showCustomSnackBarWidget(getTranslated('select_identity_type', context), context, sanckBarType: SnackBarType.warning);
    } else if(deliveryManProvider.identityNumber.text.trim().isEmpty){
      showCustomSnackBarWidget(getTranslated('identity_number_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(deliveryManProvider.identityImages.isEmpty && widget.deliveryMan == null){
      showCustomSnackBarWidget(getTranslated('identity_image_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else{
      DeliveryManBody deliveryManBody =  DeliveryManBody(
        id: widget.deliveryMan != null ?widget.deliveryMan!.id : 0,
          fName: deliveryManProvider.firstNameController.text.trim(),
          lName: deliveryManProvider.lastNameController.text.trim(),
          address: deliveryManProvider.addressController.text.trim(),
          phone: deliveryManProvider.phoneController.text.trim(),
          email: deliveryManProvider.emailController.text.trim(),
          countryCode: deliveryManProvider.countryDialCode,
          identityNumber: deliveryManProvider.identityNumber.text.trim(),
          identityType: deliveryManProvider.identityType,
          password: deliveryManProvider.passwordController.text.trim(),
          confirmPassword: deliveryManProvider.confirmPasswordController.text.trim());
      deliveryManProvider.addNewDeliveryMan(context, deliveryManBody, isUpdate: widget.deliveryMan != null).then((value){
        if(value.isSuccess){
          _tabController!.animateTo((_tabController!.index + 1) % 2);
          selectedIndex = _tabController!.index + 1;
          deliveryManProvider.setIndexForTabBar(selectedIndex);
          Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(
              builder: (BuildContext context) => const DeliveryManSetupScreen()));
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer2<DeliveryManController, AuthController>(
      builder: (context, deliveryManProvider, authController, _) {
        final bool isFirstStep = deliveryManProvider.selectionTabIndex == 1;

        return Scaffold(
          appBar: CustomAppBarWidget(
              title: getTranslated(widget.deliveryMan != null ? 'edit_profile' : 'add_delivery_man', context)),
          body: Column(children: [
            const SizedBox(height: 6),
            LavkooChoicesWidget<int>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              choices: <int, String>{
                0: '1. ${getTranslated('delivery_man_info', context)}',
                1: '2. ${getTranslated('account_info', context)}',
              },
              chosen: isFirstStep ? 0 : 1,
              onChosen: (int step) => _tabController!.animateTo(step),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: TabBarView(controller: _tabController, children: [
                DeliveryManInfoWidget(deliveryMan: widget.deliveryMan),
                DeliveryManInfoWidget(isPassword: true, deliveryMan: widget.deliveryMan),
              ]),
            ),
          ]),
          bottomNavigationBar: isFirstStep
              ? LavkooBottomBarWidget(children: [
                  CustomButtonWidget(
                      btnTxt: getTranslated('next', context), onTap: () => _next(deliveryManProvider)),
                ])
              : LavkooBottomBarWidget(children: [
                  CustomButtonWidget(
                    btnTxt: getTranslated('back', context),
                    backgroundColor: palette.surfaceAlt,
                    fontColor: palette.text,
                    onTap: () {
                      _tabController!.animateTo((_tabController!.index + 1) % 2);
                      selectedIndex = _tabController!.index + 1;
                      deliveryManProvider.setIndexForTabBar(selectedIndex);
                    },
                  ),
                  CustomButtonWidget(
                    btnTxt: getTranslated('submit', context),
                    isLoading: deliveryManProvider.isLoading,
                    onTap: () => _submit(deliveryManProvider, authController),
                  ),
                ]),
        );
      },
    );
  }
}
