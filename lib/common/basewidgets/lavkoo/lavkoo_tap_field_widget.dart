import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A field of a form that is answered elsewhere: touching it opens a calendar, a list or a page.
class LavkooTapFieldWidget extends StatelessWidget {
  const LavkooTapFieldWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.icon = Icons.keyboard_arrow_down_rounded,
    this.isRequired = false,
    this.isNamedAbove = false,
    this.fault,
  });

  /// Already in the words of the reader, as are [value] and [placeholder].
  final String label;
  final String? value;
  final String? placeholder;
  final VoidCallback? onTap;
  final IconData icon;
  final bool isRequired;

  /// Under its name like a [LavkooFieldWidget], for a form that holds both.
  final bool isNamedAbove;

  /// What is wrong with the answer.
  final String? fault;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isEmpty = value == null || value!.isEmpty;

    if (isNamedAbove) {
      return LavkooFieldWidget(
          name: label,
          isRequired: isRequired,
          fault: fault,
          child: _field(palette, isEmpty));
    }

    return fault == null
        ? _field(palette, isEmpty)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _field(palette, isEmpty),
              LavkooFaultWidget(fault!),
            ],
          );
  }

  Widget _field(LavkooPalette palette, bool isEmpty) {
    return Semantics(
      button: true,
      label: isNamedAbove ? label : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        onTap: onTap,
        child: InputDecorator(
          isEmpty: isEmpty && placeholder == null,
          decoration: InputDecoration(
            isDense: true,
            enabledBorder:
                fault == null ? null : LavkooShape.field(palette.error),
            contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 13, 0, 13),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 44, minHeight: 24),
            suffixIcon: Icon(icon, size: 22, color: palette.mutedText),
            label: isNamedAbove
                ? null
                : Text.rich(TextSpan(children: <InlineSpan>[
                    TextSpan(text: label),
                    if (isRequired)
                      TextSpan(
                          text: ' *', style: TextStyle(color: palette.warning)),
                  ])),
          ),
          child: Text(isEmpty ? placeholder ?? '' : value!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(
                  fontSize: 14.5,
                  height: 1.4,
                  color: isEmpty ? palette.mutedText : palette.text)),
        ),
      ),
    );
  }
}
