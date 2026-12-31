import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/waiting_change.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the seller asked to change and what became of it. While it waits it can be taken back.
class WaitingChangeWidget extends StatelessWidget {
  const WaitingChangeWidget(
      {super.key, required this.productId, required this.change});

  final int? productId;
  final WaitingChange change;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNoticeWidget(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      icon: change.isWaiting
          ? Icons.hourglass_empty_rounded
          : Icons.info_outline_rounded,
      color: change.isWaiting ? palette.warning : palette.error,
      title: getTranslated(
          change.isWaiting
              ? 'change_waits_for_the_platform'
              : 'change_was_refused',
          context),
      action: change.isWaiting
          ? TextButton(
              onPressed: () => context
                  .read<ProductDetailsController>()
                  .takeBackTheChange(productId),
              child: Text(getTranslated('take_the_change_back', context)!),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (change.parts.isNotEmpty) Text(change.parts),
          if (change.isWaiting)
            Text(getTranslated('buyers_see_it_as_it_was', context)!),
          if (change.reason case final String reason
              when !change.isWaiting && reason.isNotEmpty)
            Text(reason),
        ],
      ),
    );
  }
}
