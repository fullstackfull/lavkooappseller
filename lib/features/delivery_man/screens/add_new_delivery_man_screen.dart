import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_body.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/faults_of_a_rider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_info_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Adds a delivery man or changes one: his badge fills while two steps are written, who he is and how he
/// signs in. What is missing is said at its field.
class AddNewDeliveryManScreen extends StatefulWidget {
  const AddNewDeliveryManScreen({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  State<AddNewDeliveryManScreen> createState() =>
      _AddNewDeliveryManScreenState();
}

class _AddNewDeliveryManScreenState extends State<AddNewDeliveryManScreen>
    with TickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 2, vsync: this);
  late final DeliveryManController _riders =
      context.read<DeliveryManController>();
  late final AuthController _auth = context.read<AuthController>();
  final Map<RiderField, GlobalKey> _places = <RiderField, GlobalKey>{
    for (final RiderField field in RiderField.values) field: GlobalKey(),
  };
  Map<RiderField, String> _faults = <RiderField, String>{};

  bool get _isNew => widget.deliveryMan == null;

  @override
  void initState() {
    super.initState();
    _riders.setIndexForTabBar(1, isNotify: false);
    if (_auth.showPassView) _auth.showHidePass(isUpdate: false);
    _tabController.addListener(
        () => _riders.setIndexForTabBar(_tabController.index == 0 ? 1 : 0));
    _loadData();
  }

  /// What was typed for somebody else is not his.
  void _loadData() {
    final DeliveryMan? rider = widget.deliveryMan;
    _riders.firstNameController.text = rider?.fName ?? '';
    _riders.lastNameController.text = rider?.lName ?? '';
    _riders.emailController.text = rider?.email ?? '';
    _riders.phoneController.text = rider?.phone ?? '';
    _riders.addressController.text = rider?.address ?? '';
    _riders.identityNumber.text = rider?.identityNumber ?? '';
    _riders.passwordController.clear();
    _riders.confirmPasswordController.clear();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _next() {
    if (!_isRight(faultsOfThePerson(_riders, isNew: _isNew))) return;
    _tabController.animateTo(1);
  }

  /// Shows [faults] at their fields, and leads to the first of them.
  bool _isRight(Map<RiderField, String> faults) {
    setState(() => _faults = faults);
    if (faults.isEmpty) return true;

    final RiderField first = RiderField.values.firstWhere(faults.containsKey);
    final int step = first.index < RiderField.password.index ? 0 : 1;
    if (_tabController.index != step) _tabController.animateTo(step);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? place = _places[first]!.currentContext;
      if (place == null) return;
      Scrollable.ensureVisible(place,
          alignment: .2, duration: LavkooMotion.of(context).duration);
    });

    return false;
  }

  /// A field that is being put right says nothing more until it is looked at again.
  void _typed(RiderField field) {
    if (_faults.containsKey(field)) {
      setState(() => _faults = Map<RiderField, String>.of(_faults)..remove(field));
    }
  }

  Future<void> _submit() async {
    if (!_isRight(<RiderField, String>{
      ...faultsOfThePerson(_riders, isNew: _isNew),
      ...faultsOfTheSignIn(_riders,
          isNew: _isNew, isStrong: _auth.isPasswordValid()),
    })) {
      return;
    }

    final DeliveryManBody body = DeliveryManBody(
        id: widget.deliveryMan?.id ?? 0,
        fName: _riders.firstNameController.text.trim(),
        lName: _riders.lastNameController.text.trim(),
        address: _riders.addressController.text.trim(),
        phone: _riders.phoneController.text.trim(),
        email: _riders.emailController.text.trim(),
        countryCode: _riders.countryDialCode,
        identityNumber: _riders.identityNumber.text.trim(),
        identityType: _riders.identityType,
        password: _riders.passwordController.text.trim(),
        confirmPassword: _riders.confirmPasswordController.text.trim());
    final ResponseModel answer =
        await _riders.addNewDeliveryMan(context, body, isUpdate: !_isNew);
    if (!answer.isSuccess) return;

    await Navigator.of(Get.context!).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => const DeliveryManSetupScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final bool isFirstStep = riders.selectionTabIndex == 1;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated(
              _isNew ? 'add_delivery_man' : 'edit_profile', context)),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: LavkooSegmentsWidget<int>(
            isWide: true,
            segments: <int, String>{
              0: '1. ${getTranslated('delivery_man_info', context)}',
              1: '2. ${getTranslated('account_info', context)}',
            },
            chosen: isFirstStep ? 0 : 1,
            onChosen: _tabController.animateTo,
          ),
        ),
        Expanded(
          child: TabBarView(controller: _tabController, children: <Widget>[
            for (final bool isPassword in const <bool>[false, true])
              DeliveryManInfoWidget(
                isPassword: isPassword,
                deliveryMan: widget.deliveryMan,
                faults: _faults,
                places: _places,
                onTyped: _typed,
              ),
          ]),
        ),
      ]),
      bottomNavigationBar: LavkooBottomBarWidget(
        children: isFirstStep
            ? <Widget>[
                FilledButton(
                    onPressed: _next,
                    child: Text(getTranslated('next', context)!)),
              ]
            : <Widget>[
                OutlinedButton(
                    onPressed: () => _tabController.animateTo(0),
                    child: Text(getTranslated('back', context)!)),
                LavkooBusyButtonWidget(
                  text: getTranslated(_isNew ? 'add' : 'save', context)!,
                  isBusy: riders.isLoading,
                  onPressed: _submit,
                ),
              ],
      ),
    );
  }
}
