import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/notification/domain/models/notification_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A notice as a letter: sealed with light and on its own paper until it is opened, and a quiet line of
/// the day afterwards.
class NoticeWidget extends StatelessWidget {
  const NoticeWidget({super.key, required this.notice, required this.onOpen});

  final NotificationItem notice;
  final VoidCallback onOpen;

  bool get _isSealed => notice.notificationSeenStatus == 0;

  @override
  Widget build(BuildContext context) => _isSealed
      ? LavkooPaneWidget(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          onTap: onOpen,
          child: _letter(context),
        )
      : LavkooPressWidget(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            child: _letter(context),
          ),
        );

  Widget _letter(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(
      spacing: 14,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Seal(isWhole: _isSealed),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: <Widget>[
              LavkooNameText(notice.title ?? '',
                  style: LavkooType.label.copyWith(
                      fontSize: 15.5,
                      height: 1.4,
                      color: _isSealed ? palette.text : palette.secondText)),
              if (notice.description?.isNotEmpty ?? false)
                LavkooNameText(notice.description!,
                    maxLines: 2,
                    style: LavkooType.note
                        .copyWith(height: 1.5, color: palette.mutedText)),
              Text(DayNames.hour(context, notice.createdAt),
                  style: LavkooType.small.copyWith(color: palette.mutedText)),
            ],
          ),
        ),
        if (notice.imageUrl?.isNotEmpty ?? false)
          LavkooPhotoWidget(
              url: notice.imageUrl!,
              width: 58,
              height: 58,
              corners: BorderRadius.circular(14)),
      ],
    );
  }
}

/// The seal of a letter. It goes out when the letter is opened.
class _Seal extends StatelessWidget {
  const _Seal({required this.isWhole});

  final bool isWhole;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      label: isWhole ? getTranslated('unread', context) : null,
      child: AnimatedContainer(
        duration: LavkooMotion.of(context).duration,
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isWhole ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
          border: Border.all(
              color: isWhole ? Colors.transparent : palette.strongBorder),
        ),
        child: Icon(
            isWhole ? Icons.notifications_none_rounded : Icons.done_rounded,
            size: 21,
            color: isWhole ? LavkooLight.onSandLamp : palette.mutedText),
      ),
    );
  }
}
