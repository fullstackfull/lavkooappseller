import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A coupon or a discount that lies on the bill, with what it takes off and the way to take it off again.
class OnTheBillAlreadyWidget extends StatelessWidget {
  const OnTheBillAlreadyWidget({
    super.key,
    required this.icon,
    required this.takesOff,
    required this.onTakeOff,
    this.name,
  });

  final IconData icon;
  final String takesOff;
  final VoidCallback onTakeOff;

  /// The code of a coupon.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(children: <Widget>[
        Icon(icon, size: 20, color: palette.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (name case final String code)
                LavkooNameText(code,
                    maxLines: 1,
                    style: LavkooType.label.copyWith(color: palette.text)),
              LavkooFigureText(takesOff,
                  size: 20, weight: 500, color: palette.text),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onTakeOff();
          },
          style: TextButton.styleFrom(foregroundColor: palette.error),
          child: Text(getTranslated('take_off_the_bill', context)!),
        ),
      ]),
    );
  }
}
