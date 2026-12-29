import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The badge a delivery man will wear, which fills as the form under it is filled: his face, his name,
/// his number and the paper he is known by.
class RiderBadgeWidget extends StatelessWidget {
  const RiderBadgeWidget({super.key, required this.riders, this.rider});

  final DeliveryManController riders;

  /// Whose details are changed, or nobody while a new one is added.
  final DeliveryMan? rider;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            riders.firstNameController,
            riders.lastNameController,
            riders.phoneController,
            riders.identityNumber,
          ]),
          builder: (BuildContext context, _) => _written(context),
        ),
      );

  Widget _written(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = riderName(riders.firstNameController.text.trim(),
        riders.lastNameController.text.trim());
    final String phone = riders.phoneController.text.trim();
    final String number = riders.identityNumber.text.trim();
    final String? kind = riders.identityTypeList
        .where((String type) => isSameIdentity(type, riders.identityType))
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 54,
            height: 9,
            decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: palette.strongBorder)),
          ),
        ),
        const SizedBox(height: 16),
        Row(children: <Widget>[
          LavkooFaceWidget(
            name: name,
            address: rider?.imageFullUrl?.path,
            path: riders.profileImage?.path,
            size: 92,
            onPick: () => riders.pickImage(true, false),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: <Widget>[
                Text(getTranslated('badge_of_a_delivery_man', context)!,
                    style: LavkooType.note.copyWith(color: palette.accent)),
                LavkooNameText(
                    name.isEmpty
                        ? getTranslated('name_to_come', context)!
                        : name,
                    maxLines: 2,
                    style: LavkooType.words(22, FontWeight.w800,
                        name.isEmpty ? palette.mutedText : palette.text)),
                Text(
                    phone.isEmpty
                        ? getTranslated('phone_to_come', context)!
                        : lavkooApart('${riders.countryDialCode} $phone'),
                    style: LavkooType.note.copyWith(
                        fontSize: 15,
                        color: phone.isEmpty
                            ? palette.mutedText
                            : palette.secondText)),
              ],
            ),
          ),
        ]),
        const LavkooDottedLineWidget(height: 30),
        Text(
            kind == null && number.isEmpty
                ? getTranslated('identity_to_come', context)!
                : <String>[
                    if (kind != null) identityName(context, kind),
                    if (number.isNotEmpty) lavkooApart(number),
                  ].join(': '),
            style: LavkooType.note.copyWith(
                color: kind == null && number.isEmpty
                    ? palette.mutedText
                    : palette.secondText)),
      ],
    );
  }
}

/// Whether [given], as the server keeps it, is the [type] of the list.
bool isSameIdentity(String type, String? given) =>
    given != null &&
    type.toLowerCase().replaceAll(' ', '_') ==
        given.toLowerCase().replaceAll(' ', '_');

/// The names the server knows are English; the seller reads them in his own words.
String identityName(BuildContext context, String type) =>
    getTranslated(
        switch (type) {
          'Passport' => 'passport',
          'Driving Licence' => 'driving_license',
          'Nid' => 'nid',
          _ => 'company_id',
        },
        context) ??
    type;
