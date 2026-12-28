import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/add_new_customer_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// Whom the bill is for, at its head. A touch chooses another customer, the button writes a new one down.
class BillCustomerWidget extends StatelessWidget {
  const BillCustomerWidget({super.key});

  static void choose(BuildContext context) {
    LavkooOpening.touched(context);
    Navigator.push(context,
        MaterialPageRoute<void>(builder: (_) => const CustomerSearchScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final CustomerController customer = context.watch<CustomerController>();
    final bool isWalkIn = PosCustomerId.isWalkIn(customer.customerId);
    final String name = isWalkIn
        ? getTranslated('walk_in_customer', context)!
        : customer.customerSelectedName ?? '';
    final String phone = customer.customerSelectedMobile ?? '';
    final bool hasPhone = !isWalkIn && phone.contains(RegExp('[1-9]'));

    return Row(children: <Widget>[
      Expanded(
        child: Semantics(
          button: true,
          label: lavkooSpoken(<String?>[
            '${getTranslated('customer', context)}: $name',
            if (hasPhone) phone
          ]),
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(LavkooShape.inner),
            onTap: () => choose(context),
            child: Row(spacing: 12, children: <Widget>[
              LavkooFaceWidget(name: isWalkIn ? '' : name, size: 48),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LavkooNameText(name,
                        maxLines: LavkooLetters.areLarge(context) ? 2 : 1,
                        style: LavkooType.title.copyWith(color: palette.text)),
                    if (hasPhone)
                      Text(phone,
                          textDirection: TextDirection.ltr,
                          style: LavkooType.note
                              .copyWith(color: palette.mutedText))
                    else
                      Text(getTranslated('choose_a_customer', context)!,
                          style:
                              LavkooType.small.copyWith(color: palette.accent)),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
      LavkooRoundButtonWidget(
        icon: Icons.person_add_alt_rounded,
        label: getTranslated('add_new_customer', context)!,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const AddNewCustomerScreen())),
      ),
    ]);
  }
}
