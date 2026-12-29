import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The card of a customer who is being written down. What is not known yet is a line to be written on.
class CustomerCardWidget extends StatelessWidget {
  const CustomerCardWidget({
    super.key,
    required this.name,
    required this.phone,
    required this.email,
    required this.place,
  });

  final String name;
  final String phone;
  final String email;

  /// The city and the country.
  final List<String> place;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        child: Builder(builder: _onTheCard),
      );

  Widget _onTheCard(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String where =
        place.where((String part) => part.isNotEmpty).join('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          LavkooFaceWidget(name: name, size: 64),
          const Spacer(),
          if (where.isNotEmpty)
            Flexible(
              flex: 3,
              child: LavkooNameText(where,
                  maxLines: 2,
                  align: TextAlign.end,
                  style: LavkooType.note
                      .copyWith(height: 1.5, color: palette.secondText)),
            )
          else
            const _Unwritten(width: 72),
        ]),
        const SizedBox(height: 22),
        if (name.isNotEmpty)
          LavkooNameText(name,
              maxLines: 2,
              style: LavkooType.words(26, FontWeight.w600, palette.text)
                  .copyWith(height: 1.3))
        else
          Text(getTranslated('name_of_the_customer', context)!,
              style: LavkooType.words(26, FontWeight.w400, palette.mutedText)
                  .copyWith(height: 1.3)),
        const SizedBox(height: 10),
        Row(spacing: 16, children: <Widget>[
          if (phone.isNotEmpty)
            Text(phone,
                textDirection: TextDirection.ltr,
                style: LavkooType.figure(18, color: palette.text))
          else
            const _Unwritten(width: 128),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: email.isNotEmpty
                  ? Text(email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style:
                          LavkooType.note.copyWith(color: palette.secondText))
                  : const _Unwritten(width: 88),
            ),
          ),
        ]),
      ],
    );
  }
}

class _Unwritten extends StatelessWidget {
  const _Unwritten({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: 24,
        decoration: BoxDecoration(
          border: Border(
              bottom:
                  BorderSide(color: LavkooPalette.of(context).strongBorder)),
        ),
      );
}
