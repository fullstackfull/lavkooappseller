import 'dart:async';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/location_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/geo_point.dart';
import 'package:syriacosmeticsmanger/features/order/screens/select_location_screen.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/address_label_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where an order goes, or who its bill is made out to. The label of the parcel is written while one types, and its
/// stamp shows the place on the map.
class EditAddressScreen extends StatefulWidget {
  const EditAddressScreen({
    super.key,
    this.isBilling,
    this.address,
    this.city,
    this.zip,
    this.name,
    this.number,
    this.orderId,
    this.email,
    this.lat,
    this.lng,
  });

  final bool? isBilling;
  final String? address;
  final String? city;
  final String? zip;
  final String? name;
  final String? number;
  final String? email;
  final String? orderId;
  final String? lat;
  final String? lng;

  /// The word that says what keeps an address from being written, or nothing. A postcode is not asked for: not every market has one.
  static String? whatIsMissing(
      {required String address, required String name, required String number}) {
    if (address.trim().isEmpty) return 'address_is_required';
    if (name.trim().isEmpty) return 'enter_contact_person_name';
    if (number.trim().isEmpty) return 'phone_is_required';
    return number.replaceAll(RegExp(r'\D'), '').length < 6
        ? 'phone_number_is_not_valid'
        : null;
  }

  @override
  State<EditAddressScreen> createState() => EditAddressScreenState();
}

class EditAddressScreenState extends State<EditAddressScreen> {
  /// So long after the last letter the address is looked up on the map.
  static const Duration _pause = Duration(milliseconds: 1500);
  static const double _near = 16;

  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _contactPersonNameController =
      TextEditingController();
  final TextEditingController _contactPersonEmailController =
      TextEditingController();
  final TextEditingController _contactPersonNumberController =
      TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  final FocusNode _nameNode = FocusNode();
  final FocusNode _numberNode = FocusNode();
  final FocusNode _addressNode = FocusNode();

  final MapController _map = MapController();
  late final LocationController _places = context.read<LocationController>();
  late final TextEditingController _address =
      _places.locationTextEditingController;
  late final Listenable _written = Listenable.merge(<Listenable>[
    _address,
    _contactPersonNameController,
    _contactPersonNumberController,
    _cityController,
    _zipCodeController,
  ]);
  late final List<Object?> _asItCame;
  late LatLng? _point = _pointOf(widget.lat, widget.lng);
  late String _dialCode;
  Timer? _typing;
  bool _isSearching = false;

  /// An address written without the map has no place on it.
  static LatLng? _pointOf(String? latitude, String? longitude) {
    final double lat = double.tryParse(latitude ?? '') ?? 0;
    final double lng = double.tryParse(longitude ?? '') ?? 0;

    return lat == 0 && lng == 0 ? null : LatLng(lat, lng);
  }

  @override
  void initState() {
    super.initState();
    final String known = CountryCodeHelper.getCountryCode(widget.number) ?? '';
    _dialCode = known.isEmpty ? CountryCodeHelper.ofTheShop(context) : known;
    _contactPersonNumberController.text =
        CountryCodeHelper.extractPhoneNumber(known, widget.number ?? '');
    _contactPersonNameController.text = widget.name ?? '';
    _contactPersonEmailController.text = widget.email ?? '';
    _address.text = widget.address ?? '';
    _cityController.text = widget.city ?? '';
    _zipCodeController.text = widget.zip ?? '';
    _asItCame = _asItStands;
    _written.addListener(_markTheChange);
  }

  List<Object?> get _asItStands => <Object?>[
        _contactPersonNameController.text,
        _dialCode,
        _contactPersonNumberController.text,
        _address.text,
        _cityController.text,
        _zipCodeController.text,
        _point,
      ];

  bool _isChanged = false;

  void _markTheChange() {
    final bool isChanged = !listEquals(_asItStands, _asItCame);
    if (isChanged != _isChanged) setState(() => _isChanged = isChanged);
  }

  @override
  void dispose() {
    _written.removeListener(_markTheChange);
    _typing?.cancel();
    _map.dispose();
    for (final ChangeNotifier part in <ChangeNotifier>[
      _contactPersonNameController,
      _contactPersonEmailController,
      _contactPersonNumberController,
      _cityController,
      _zipCodeController,
      _nameNode,
      _numberNode,
      _addressNode,
    ]) {
      part.dispose();
    }
    super.dispose();
  }

  void _lookUpSoon() {
    _typing?.cancel();
    _typing = Timer(_pause, _lookUp);
  }

  /// Looks for what was typed on the map. The place stays where it was when nobody knows the address.
  Future<void> _lookUp() async {
    final String address = <String>[_address.text, _cityController.text]
        .map((String part) => part.trim())
        .where((String part) => part.isNotEmpty)
        .join(', ');
    if (address.isEmpty || _isSearching) return;

    setState(() => _isSearching = true);
    final GeoPoint? found = await _places.findAddress(address);
    if (!mounted) return;
    setState(() => _isSearching = false);
    if (found != null) _show(found.toLatLng());
  }

  void _show(LatLng point) {
    final bool wasThere = _point != null;
    setState(() => _point = point);
    _markTheChange();
    if (wasThere && _hasMap) _map.move(point, _near);
  }

  bool get _hasMap =>
      context.read<SplashController>().configModel?.mapApiStatus == 1;

  Future<void> _chooseOnTheMap() async {
    FocusScope.of(context).unfocus();
    final LatLng? chosen = await Navigator.of(context).push(
        MaterialPageRoute<LatLng>(
            builder: (_) => SelectLocationScreen(initialPosition: _point)));
    if (chosen == null || !mounted) return;
    _show(chosen);
    unawaited(
        _places.updatePosition(GeoPoint.fromLatLng(chosen), isChosen: true));
  }

  void _save() {
    if (!_form.currentState!.validate()) {
      return switch (_missing()) {
        'address_is_required' => _addressNode,
        'enter_contact_person_name' => _nameNode,
        _ => _numberNode,
      }
          .requestFocus();
    }

    context.read<OrderController>().editShippingAndBillingAddress(
          orderID: widget.orderId,
          addressType: widget.isBilling ?? false ? 'billing' : 'shipping',
          contactPersonName: _contactPersonNameController.text.trim(),
          phone: '$_dialCode${_contactPersonNumberController.text.trim()}',
          city: _cityController.text.trim(),
          zip: _zipCodeController.text.trim(),
          address: _address.text.trim(),
          email: _contactPersonEmailController.text.trim(),
          latitude: _point?.latitude.toString() ?? widget.lat ?? '0',
          longitude: _point?.longitude.toString() ?? widget.lng ?? '0',
        );
  }

  String? _missing({String? address, String? name, String? number}) =>
      EditAddressScreen.whatIsMissing(
          address: address ?? _address.text,
          name: name ?? _contactPersonNameController.text,
          number: number ?? _contactPersonNumberController.text);

  /// What a single field lacks, the other two taken for good.
  String? _fault(String? key) => key == null
      ? null
      : getTranslated(key, context);

  @override
  Widget build(BuildContext context) {
    final bool isSaving =
        context.select<OrderController, bool>((orders) => orders.isAddressLoading);

    return AskBeforeLeavingWidget(
      isChanged: _isChanged,
      child: Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('update_address', context), onBackPressed: () => Navigator.of(context).maybePop()),
      body: Column(children: <Widget>[
        Expanded(
          child: Form(
            key: _form,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                ListenableBuilder(
                  listenable: _written,
                  builder: (BuildContext context, _) => AddressLabelWidget(
                    title: getTranslated(
                        widget.isBilling ?? false
                            ? 'billing_address'
                            : 'delivery_address',
                        context)!,
                    name: _contactPersonNameController.text,
                    phone: _contactPersonNumberController.text.trim().isEmpty
                        ? ''
                        : '$_dialCode ${_contactPersonNumberController.text.trim()}',
                    address: _address.text,
                    city: _cityController.text,
                    zip: _zipCodeController.text,
                    stamp: _hasMap
                        ? AddressStampWidget(
                            place: _point,
                            map: _map,
                            isSearching: _isSearching,
                            onTap: _chooseOnTheMap)
                        : null,
                  ),
                ),
                ..._whom(),
                ..._where(),
              ],
            ),
          ),
        ),
        LavkooBottomBarWidget(children: <Widget>[
          LavkooBusyButtonWidget(
            text: getTranslated('save_the_address', context)!,
            isBusy: isSaving,
            onPressed: _save,
          ),
        ]),
      ]),
    ));
  }

  static const EdgeInsets _headingRoom = EdgeInsets.fromLTRB(4, 26, 4, 12);

  List<Widget> _whom() => <Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('who_receives_it', context)!,
            padding: _headingRoom),
        LavkooFieldWidget(
          name: getTranslated('contact_person_name', context)!,
          isRequired: true,
          child: TextFormField(
            controller: _contactPersonNameController,
            focusNode: _nameNode,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const <String>[AutofillHints.name],
            decoration: InputDecoration(
                hintText: getTranslated('enter_contact_person_name', context)),
            validator: (String? name) => _fault(
                _missing(address: '-', name: name ?? '', number: '000000')),
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('contact_person_number', context)!,
          isRequired: true,
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CodePickerWidget(
                  onChanged: (CountryCode country) {
                    setState(() => _dialCode = country.dialCode ?? _dialCode);
                    _markTheChange();
                  },
                  initialSelection: _dialCode,
                  favorite: <String>[CountryCodeHelper.ofTheShop(context)],
                  showDropDownButton: true,
                  padding: EdgeInsets.zero,
                  showFlagMain: true,
                  textStyle: LavkooType.label
                      .copyWith(color: LavkooPalette.of(context).text),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _contactPersonNumberController,
                    focusNode: _numberNode,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                        hintText: getTranslated(
                            'enter_contact_person_number', context)),
                    validator: (String? number) => _fault(_missing(
                        address: '-', name: '-', number: number ?? '')),
                  ),
                ),
              ]),
        ),
      ];

  List<Widget> _where() => <Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('where_it_goes', context)!,
            padding: _headingRoom),
        LavkooFieldWidget(
          name: getTranslated('address_line_02', context)!,
          isRequired: true,
          child: TextFormField(
            controller: _address,
            focusNode: _addressNode,
            keyboardType: TextInputType.streetAddress,
            textInputAction: TextInputAction.next,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
                hintText: getTranslated('street_and_house', context)),
            onChanged: (_) => _lookUpSoon(),
            validator: (String? address) => _fault(_missing(
                address: address ?? '', name: '-', number: '000000')),
          ),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            flex: 3,
            child: LavkooFieldWidget(
              name: getTranslated('city', context)!,
              child: TextFormField(
                controller: _cityController,
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _lookUpSoon(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: LavkooFieldWidget(
              name: getTranslated('zip', context)!,
              child: TextFormField(
                controller: _zipCodeController,
                textInputAction: TextInputAction.done,
                textDirection: TextDirection.ltr,
              ),
            ),
          ),
        ]),
      ];
}
