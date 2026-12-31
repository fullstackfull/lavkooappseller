import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/beside_a_product_field.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a member says to one product, what stands beside it, and in a routine when it is used. It answers with the product as it was written here.
class WhatISayToItSheet extends StatefulWidget {
  const WhatISayToItSheet(
      {super.key, required this.product, required this.hasSteps, this.besides});

  final OwnProduct product;
  final bool hasSteps;

  /// What the shop allows beside a product, or nothing for a list it does not say so of.
  final BesideRules? besides;

  @override
  State<WhatISayToItSheet> createState() => _WhatISayToItSheetState();
}

class _WhatISayToItSheetState extends State<WhatISayToItSheet> {
  late final TextEditingController _says =
      TextEditingController(text: widget.product.says);
  late OwnProduct _product = widget.product;
  late final TextEditingController _step =
      TextEditingController(text: widget.product.step);

  @override
  void dispose() {
    _says.dispose();
    _step.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: widget.product.name,
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_product.saying(
                says: _says.text.trim(), step: _step.text.trim())),
            child: Text(getTranslated('save', context)!),
          ),
        ],
        child: Column(children: <Widget>[
          if (widget.hasSteps)
            LavkooFieldWidget(
              name: getTranslated('member_step', context)!,
              child: TextField(
                controller: _step,
                maxLength: 60,
                decoration: InputDecoration(
                    counterText: '',
                    hintText: getTranslated('member_step_hint', context)),
              ),
            ),
          LavkooFieldWidget(
            name: getTranslated('member_says', context)!,
            child: TextField(
              controller: _says,
              maxLength: 300,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(
                  counterText: '',
                  hintText: getTranslated('member_says_hint', context)),
            ),
          ),
          if (widget.besides case final BesideRules rules
              when rules.allowed.isNotEmpty || _product.beside != null)
            BesideAProductField(
              rules: rules,
              beside: _product.beside,
              onChanged: (OwnBeside? chosen) =>
                  setState(() => _product = _product.withBeside(chosen)),
            ),
        ]),
      );
}
