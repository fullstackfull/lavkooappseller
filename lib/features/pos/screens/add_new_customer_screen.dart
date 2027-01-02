import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/address/controllers/address_places_controller.dart';
import 'package:syriacosmeticsmanger/features/address/widgets/places_of_an_address_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/customer_body.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/customer_card_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/home_country.dart';

/// Writes a new customer down at the counter. The card of the customer stands over the fields and fills while they are
/// written.
class AddNewCustomerScreen extends StatefulWidget {
  const AddNewCustomerScreen({super.key});

  @override
  State<AddNewCustomerScreen> createState() => _AddNewCustomerScreenState();
}

/// A field of the page: what is written in it, its name, and what is said when it stays empty.
typedef _Part = ({TextEditingController text, FocusNode node, String name, String missing});

class _AddNewCustomerScreenState extends State<AddNewCustomerScreen> {
  static const EdgeInsets _headingRoom = EdgeInsets.fromLTRB(4, 26, 4, 12);

  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _fName = TextEditingController();
  final TextEditingController _lName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _country = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _zipCode = TextEditingController();
  final TextEditingController _address = TextEditingController();

  final TextEditingController _district = TextEditingController();
  final TextEditingController _nationalAddress = TextEditingController();

  /// Null where the shop does not serve its places: the page then asks for the country, the city and the postcode in plain fields.
  late final AddressPlacesController? _places =
      AddressPlacesController.where(context);

  late final List<_Part> _parts = <_Part>[
    _part(_fName, 'first_name', 'first_name_is_required'),
    _part(_lName, 'last_name', 'last_name_is_required'),
    _part(_email, 'email_address', 'email_is_required'),
    _part(_phone, 'ENTER_MOBILE_NUMBER', 'phone_is_required'),
    _part(_country, 'country', 'country_is_required'),
    _part(_city, 'city', 'city_is_required'),
    _part(_zipCode, 'zip_code', 'zip_is_required'),
    _part(_address, 'address', 'address_is_required'),
  ];
  late final Listenable _written = Listenable.merge(<Listenable>[
    for (final _Part part in _parts) part.text,
  ]);

  late String _dialCode = CountryCodeHelper.ofTheShop(context);
  bool _isSent = false;
  String? _whyNot;

  static _Part _part(TextEditingController text, String name, String missing) =>
      (text: text, node: FocusNode(), name: name, missing: missing);

  @override
  void initState() {
    super.initState();
    _places?.open(
        country: context.read<SplashController>().configModel?.countryCode ??
            HomeCountry.current.code);
  }

  /// The fields that stand on the page. Those of the place are looked at where they are asked for.
  Iterable<_Part> get _shown => _places == null
      ? _parts
      : _parts.where((_Part part) =>
          ![_country, _city, _zipCode].contains(part.text));

  @override
  void dispose() {
    _places?.dispose();
    _district.dispose();
    _nationalAddress.dispose();
    for (final _Part part in _parts) {
      part.text.dispose();
      part.node.dispose();
    }
    super.dispose();
  }

  String? _faultOf(_Part part, String written) {
    if (written.trim().isEmpty) return getTranslated(part.missing, context);

    return part.text == _email && EmailChecker.isNotValid(written.trim())
        ? getTranslated('email_is_ot_valid', context)
        : null;
  }

  Future<void> _add() async {
    if (!_form.currentState!.validate()) {
      LavkooHaptics.warning();

      return _shown
          .where((_Part part) => _faultOf(part, part.text.text) != null)
          .firstOrNull
          ?.node
          .requestFocus();
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSent = true;
      _whyNot = null;
    });
    final String? why = await context.read<CartController>().addNewCustomer(
          CustomerBody(
            fName: _fName.text.trim(),
            lName: _lName.text.trim(),
            email: _email.text.trim(),
            phone: '$_dialCode${_phone.text.trim()}',
            country: _country.text.trim(),
            city: _city.text.trim(),
            zipCode: _zipCode.text.trim(),
            address: _address.text.trim(),
            place: _places?.toBeKept(
                district: _district.text,
                nationalAddress: _nationalAddress.text),
          ),
        );
    if (!mounted) return;
    if (why != null) {
      LavkooHaptics.error();

      return setState(() {
        _isSent = false;
        _whyNot = why;
      });
    }
    showCustomSnackBarWidget(
        getTranslated('customer_is_written_down', context), context,
        isError: false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _written,
        builder: (BuildContext context, Widget? form) => AskBeforeLeavingWidget(
          isChanged: !_isSent &&
              _shown.any((_Part part) => part.text.text.trim().isNotEmpty),
          child: Scaffold(
            appBar: CustomAppBarWidget(
                title: getTranslated('add_new_customer', context),
                onBackPressed: () => Navigator.of(context).maybePop()),
            body: form,
          ),
        ),
        child: Column(children: <Widget>[
          Expanded(
            child: Form(
              key: _form,
              autovalidateMode: AutovalidateMode.onUnfocus,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: <Widget>[
                  ListenableBuilder(
                    listenable: _written,
                    builder: (BuildContext context, _) => CustomerCardWidget(
                      name: '${_fName.text.trim()} ${_lName.text.trim()}'.trim(),
                      phone: _phone.text.trim().isEmpty
                          ? ''
                          : '$_dialCode ${_phone.text.trim()}',
                      email: _email.text.trim(),
                      place: <String>[
                        _city.text.trim(),
                        _country.text.trim(),
                      ],
                    ),
                  ),
                  ..._who(),
                  ..._where(),
                ],
              ),
            ),
          ),
          LavkooBottomBarWidget(
            above: _whyNot == null
                ? null
                : LavkooNoticeWidget(
                    icon: Icons.error_outline_rounded,
                    color: LavkooPalette.of(context).error,
                    title: getTranslated('customer_was_not_added', context),
                    margin: EdgeInsets.zero,
                    child: Text(_whyNot!)),
            children: <Widget>[
              LavkooBusyButtonWidget(
                text: getTranslated('add_the_customer', context)!,
                isBusy: _isSent,
                onPressed: _add,
              ),
            ],
          ),
        ]),
      );

  List<Widget> _who() => <Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('who_it_is', context)!, padding: _headingRoom),
        Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: <Widget>[
          Expanded(child: _field(_fName, type: TextInputType.name, hint: AutofillHints.givenName)),
          Expanded(child: _field(_lName, type: TextInputType.name, hint: AutofillHints.familyName)),
        ]),
        _field(_phone,
            type: TextInputType.phone,
            hint: AutofillHints.telephoneNumberNational,
            before: CodePickerWidget(
              onChanged: (CountryCode country) =>
                  setState(() => _dialCode = country.dialCode ?? _dialCode),
              initialSelection: _dialCode,
              favorite: <String>[CountryCodeHelper.ofTheShop(context)],
              showDropDownButton: true,
              padding: EdgeInsets.zero,
              showFlagMain: true,
              textStyle: LavkooType.label
                  .copyWith(color: LavkooPalette.of(context).text),
            )),
        _field(_email, type: TextInputType.emailAddress, hint: AutofillHints.email),
      ];

  List<Widget> _where() => <Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('where_they_live', context)!,
            padding: _headingRoom),
        if (_places case final AddressPlacesController places?)
          PlacesOfAnAddressWidget(
              places: places,
              country: _country,
              city: _city,
              postcode: _zipCode,
              district: _district,
              nationalAddress: _nationalAddress)
        else ...<Widget>[
          _field(_country, type: TextInputType.text, hint: AutofillHints.countryName),
          Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: <Widget>[
            Expanded(flex: 3, child: _field(_city, type: TextInputType.streetAddress, hint: AutofillHints.addressCity)),
            Expanded(flex: 2, child: _field(_zipCode, type: TextInputType.text, hint: AutofillHints.postalCode)),
          ]),
        ],
        _field(_address, type: TextInputType.streetAddress, hint: AutofillHints.fullStreetAddress),
      ];

  Widget _field(TextEditingController text,
      {required TextInputType type, required String hint, Widget? before}) {
    final _Part part = _parts.firstWhere((_Part part) => part.text == text);
    final bool isLatin = text == _phone || text == _email || text == _zipCode;
    final Widget field = TextFormField(
      controller: text,
      focusNode: part.node,
      keyboardType: type,
      autofillHints: <String>[hint],
      textDirection: isLatin ? TextDirection.ltr : null,
      textAlign: isLatin && Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.start,
      textCapitalization: type == TextInputType.name
          ? TextCapitalization.words
          : TextCapitalization.none,
      textInputAction: part == _parts.last
          ? TextInputAction.done
          : TextInputAction.next,
      validator: (String? written) => _faultOf(part, written ?? ''),
    );

    return LavkooFieldWidget(
      name: getTranslated(part.name, context)!,
      isRequired: true,
      child: before == null
          ? field
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[before, Expanded(child: field)]),
    );
  }
}
