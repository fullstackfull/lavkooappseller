import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/dropdown_decorator_widget.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';


class CustomDatePickerWidget extends StatefulWidget {
  final String? title;
  final String? text;
  final String? image;
  final bool requiredField;
  final bool fromClearance;
  final bool fromVacation;
  final Function? selectDate;
  final Color? borderColor;
  final bool? prefixIcon;
  final bool? isTitleTransparent;
  final bool? iconHintColor;
  const CustomDatePickerWidget({
    super.key,
    this.title,
    this.text,
    this.image,
    this.fromClearance = false,
    this.fromVacation = false,
    this.requiredField = false,
    this.selectDate,
    this.borderColor,
    this.prefixIcon = true,
    this.isTitleTransparent = false,
    this.iconHintColor = false,
  });

  @override
  State<CustomDatePickerWidget> createState() => _CustomDatePickerWidgetState();
}

class _CustomDatePickerWidgetState extends State<CustomDatePickerWidget> {
  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Widget picture = Image.asset(widget.image!, width: 20, height: 20, color: (widget.iconHintColor ?? false) ? palette.mutedText : palette.primary);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.fromClearance ? 0 : Dimensions.paddingSizeDefault),
      child: DropdownDecoratorWidget(
        title: widget.title,
        isRequired: widget.requiredField,
        isTitleTransparent: widget.isTitleTransparent ?? false,
        child: InkWell(
          onTap: widget.selectDate as void Function()?,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: LavkooShape.touch),
            child: Row(children: [
              if (widget.prefixIcon!) ...[picture, const SizedBox(width: Dimensions.paddingSizeSmall)],
              Expanded(
                child: Text(
                  widget.text ?? '',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: robotoMedium.copyWith(fontSize: 13, color: palette.text),
                ),
              ),
              if (!widget.prefixIcon!) ...[const SizedBox(width: Dimensions.paddingSizeSmall), picture],
            ]),
          ),
        ),
      ),
    );
  }
}
