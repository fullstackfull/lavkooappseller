import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where a request stands, in its mark and its word, the same wherever it is said.
class RefundStandWidget extends StatelessWidget {
  const RefundStandWidget({super.key, required this.stand});

  final RefundStand stand;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        LavkooStateMark(stand.mark, size: 17),
        const SizedBox(width: 7),
        Flexible(
          child: Text(getTranslated(stand.word, context)!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LavkooType.small.copyWith(color: stand.colorOf(context))),
        ),
      ]);
}
