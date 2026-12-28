import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

class CustomPasswordTextFieldWidget extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintTxt;
  final FocusNode? focusNode;
  final FocusNode? nextNode;
  final TextInputAction? textInputAction;
  final bool border;
  final String? prefixIconImage;
  final Function? onChanged;


  const CustomPasswordTextFieldWidget({super.key, this.controller, this.hintTxt, this.focusNode, this.nextNode, this.textInputAction, this.border = false, this.prefixIconImage, this.onChanged});

  @override
  CustomPasswordTextFieldWidgetState createState() => CustomPasswordTextFieldWidgetState();
}

class CustomPasswordTextFieldWidgetState extends State<CustomPasswordTextFieldWidget> {
  bool _obscureText = true;
  void _toggle() {
    setState(() { _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return SizedBox(width: double.infinity,
      child: TextFormField(
          cursorColor: palette.accent,
          style: LavkooType.words(15, FontWeight.w600, palette.text),
          controller: widget.controller,
          obscureText: _obscureText,
          focusNode: widget.focusNode,
          textInputAction: widget.textInputAction ?? TextInputAction.next,
          onFieldSubmitted: (v) {
            setState(() {
              widget.textInputAction == TextInputAction.done ? FocusScope.of(context).consumeKeyboardToken()
                  : FocusScope.of(context).requestFocus(widget.nextNode);
            });
            },
          validator: (value) {
            return null;
          },
          decoration: InputDecoration(
              prefixIconConstraints: const BoxConstraints( minWidth: 20, minHeight: 20),
              prefixIcon: widget.prefixIconImage != null ?
              Container(padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration( color: palette.fill),
                  child: Image.asset(widget.prefixIconImage!,width: 20, height: 20,)):const SizedBox(),

              suffixIcon: IconButton(onPressed: _toggle,
                  tooltip: getTranslated(_obscureText ? 'show_password' : 'hide_password', context),
                  icon: Icon(_obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 21, color: palette.mutedText)),
              suffixIconConstraints:  const BoxConstraints( minWidth: 50, minHeight: 20,),
              hintText: widget.hintTxt ?? '',
              contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 15),
              isDense: true,
              filled: true,
              fillColor: palette.surface,
              hintStyle: LavkooType.words(15, FontWeight.w500, palette.mutedText)),
          onChanged: widget.onChanged as void Function(String)?,
        ),
    );
  }
}
