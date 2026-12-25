
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_question_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';


class ConfirmationDialogWidget extends StatelessWidget {
  final String icon;
  final String? title;
  final String? description;
  final Function onYesPressed;
  final bool isLogOut;
  final bool refund;
  final Color? color;
  final TextEditingController? note;
  final bool? isLoading;
  const ConfirmationDialogWidget({super.key, required this.icon, this.title, this.description, required this.onYesPressed, this.isLogOut = false, this.refund = false, this.note, this.color, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShippingController>(
      builder: (context, shippingProvider, _) => LavkooQuestionWidget(
        title: title,
        color: color ?? LavkooPalette.of(context).error,
        isBusy: shippingProvider.isLoading || (isLoading ?? false),
        onYes: () => onYesPressed(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(description ?? ''),
          if (refund) Padding(
            padding: const EdgeInsets.only(top: 14),
            child: TextFormField(
              controller: note,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(labelText: getTranslated('note', context)),
            ),
          ),
        ]),
      ),
    );
  }
}
