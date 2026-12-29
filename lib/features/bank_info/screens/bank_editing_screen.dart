import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/bank_info/controllers/bank_info_controller.dart';
import 'package:syriacosmeticsmanger/features/bank_info/widgets/bank_info_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_body.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The account the shop is paid into, being written: the card over the fields shows it as it will stand.
class BankEditingScreen extends StatefulWidget {

  final ProfileInfoModel? sellerModel;
  const BankEditingScreen({super.key, required this.sellerModel});
  @override
  BankEditingScreenState createState() => BankEditingScreenState();
}

class BankEditingScreenState extends State<BankEditingScreen> {

  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  late final TextEditingController _holderNameController = TextEditingController(text: widget.sellerModel?.holderName ?? '');
  late final TextEditingController _bankNameController = TextEditingController(text: widget.sellerModel?.bankName ?? '');
  late final TextEditingController _branchController = TextEditingController(text: widget.sellerModel?.branch ?? '');
  late final TextEditingController _accountController = TextEditingController(text: widget.sellerModel?.accountNo ?? '');

  late final List<TextEditingController> _fields = <TextEditingController>[_holderNameController, _bankNameController, _branchController, _accountController];

  /// Why it was not kept, said over the button.
  String? _said;

  @override
  void dispose() {
    for (final TextEditingController field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  /// Whether the fields say what the server has already been told.
  bool _saysWhatIsKnown(ProfileInfoModel known) => known.bankName == _bankNameController.text && known.branch == _branchController.text
      && known.holderName == _holderNameController.text && known.accountNo == _accountController.text;

  Future<void> _updateUserAccount() async {
    if (!_form.currentState!.validate()) {
      LavkooHaptics.warning();
      return;
    }
    final BankInfoController bankInfo = Provider.of<BankInfoController>(context, listen: false);
    final ProfileInfoModel known = bankInfo.bankInfoOrEmpty;
    if (_saysWhatIsKnown(known)) {
      return setState(() => _said = getTranslated('change_something', context));
    }
    setState(() => _said = null);

    final ProfileInfoModel changed = ProfileInfoModel(
      phone: known.phone,
      bankName: _bankNameController.text,
      branch: _branchController.text,
      holderName: _holderNameController.text,
      accountNo: _accountController.text,
    );
    final ProfileInfoModel seller = Provider.of<ProfileController>(context, listen: false).userInfoModel!;

    final ResponseModel? response = await bankInfo.updateBankInfo(context, changed, ProfileBody(
      sMethod: '_put', fName: seller.fName, lName: seller.lName, image: seller.image,
      bankName: _bankNameController.text, branch: _branchController.text, accountNo: _accountController.text, holderName: _holderNameController.text,
    ), Provider.of<AuthController>(context, listen: false).getUserToken());

    if (!mounted) return;
    if (response!.isSuccess) {
      Navigator.pop(context);
    } else {
      setState(() => _said = response.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('bank_info', context)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 28), children: <Widget>[
          ListenableBuilder(
            listenable: Listenable.merge(_fields),
            builder: (_, __) => BankInfoWidget(
                name: _holderNameController.text, bank: _bankNameController.text, branch: _branchController.text, accountNo: _accountController.text, isBeingWritten: true),
          ),
          const SizedBox(height: 28),
          _field('holder_name', _holderNameController, missing: 'enter_holder_name'),
          _field('bank_name', _bankNameController, missing: 'enter_bank_name', hint: 'bank_name_hint'),
          _field('branch_name', _branchController, missing: 'enter_branch_name', hint: 'branch_name_hint'),
          _field('account_no', _accountController, missing: 'enter_account_no', hint: 'account_no_hint', isLast: true),
        ]),
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        if (_said case final String said)
          LavkooNoticeWidget(
              icon: Icons.error_outline_rounded, margin: const EdgeInsets.only(bottom: 12), child: Text(said)),
        LavkooBusyButtonWidget(
          isBusy: Provider.of<BankInfoController>(context).isLoading,
          onPressed: _updateUserAccount,
          text: getTranslated('save', context)!,
        ),
      ]),
    );
  }

  /// The last of them is the number, which is typed as digits and read from the left.
  Widget _field(String name, TextEditingController controller, {required String missing, String? hint, bool isLast = false}) {
    return LavkooFieldWidget(
      name: getTranslated(name, context)!,
      isRequired: true,
      margin: EdgeInsets.only(bottom: isLast ? 0 : 18),
      child: TextFormField(
        controller: controller,
        textDirection: isLast ? TextDirection.ltr : null,
        textAlign: isLast && Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.start,
        keyboardType: isLast ? TextInputType.number : TextInputType.text,
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(hintText: hint == null ? null : getTranslated(hint, context)),
        validator: (String? written) => (written ?? '').trim().isEmpty ? getTranslated(missing, context) : null,
      ),
    );
  }
}
