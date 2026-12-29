import 'dart:io';

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/awning_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/door_of_the_shop.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/door_sign_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A picture of the shop: the one the server has, or the one just chosen on the phone.
@immutable
class ShopPicture {
  const ShopPicture({this.address, this.path});

  final String? address;
  final String? path;
}

/// The shop as its customers meet it: its cover in the window under the awning, the sign of its door,
/// its mark and its name. With [onCover] and [onMark] the two pictures are changed where they hang.
class ShopFrontWidget extends StatelessWidget {
  const ShopFrontWidget({
    super.key,
    required this.name,
    required this.door,
    required this.cover,
    required this.mark,
    this.note,
    this.trailing,
    this.foot,
    this.onDoor,
    this.onCover,
    this.onMark,
  });

  final String name;
  final ShopDoor door;
  final ShopPicture cover;
  final ShopPicture mark;

  /// Under the name, in a quieter voice.
  final String? note;

  /// At the end of the line of the name.
  final Widget? trailing;
  final Widget? foot;
  final VoidCallback? onDoor;
  final VoidCallback? onCover;
  final VoidCallback? onMark;

  static const double _sill = 20;
  static const double _window = 176;
  static const double _plate = 82;
  static const double _hangsBelow = 40;

  @override
  Widget build(BuildContext context) {
    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
      litBy: door,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Stack(clipBehavior: Clip.none, children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: _sill),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AwningWidget.overTheSides),
                  child: _windowOf(context),
                ),
                _nameLine(context),
              ],
            ),
            Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: AwningWidget(
                      isOut:
                          door == ShopDoor.open || door == ShopDoor.awaySoon),
                )),
            PositionedDirectional(
                top: _sill + _window + _hangsBelow - _plate,
                start: 14,
                child: _plateOf(context)),
            PositionedDirectional(
              top: _sill + _window - 94,
              end: 18,
              child: LavkooPressWidget(
                  onTap: onDoor, child: DoorSignWidget(door: door)),
            ),
          ]),
          if (foot != null) foot!,
        ],
      ),
    );
  }

  Widget _windowOf(BuildContext context) => _Picked(
        onPick: onCover,
        name: 'shop_cover',
        at: const AlignmentDirectional(-.94, -.12),
        child: ClipRRect(
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(22)),
          child: SizedBox(
            height: _window,
            child: AnimatedOpacity(
              duration: LavkooMotion.of(context).duration,
              // Behind a closed door the light in the window is out.
              opacity:
                  door == ShopDoor.closed || door == ShopDoor.away ? .42 : 1,
              child: _drawn(cover, BorderRadius.zero),
            ),
          ),
        ),
      );

  Widget _plateOf(BuildContext context) => _Picked(
        onPick: onMark,
        name: 'shop_logo',
        at: AlignmentDirectional.bottomEnd,
        child: Container(
          width: _plate,
          height: _plate,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: LavkooPalette.light.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 18,
                  offset: Offset(0, 8)),
            ],
          ),
          child: _drawn(mark, BorderRadius.circular(20)),
        ),
      );

  Widget _drawn(ShopPicture picture, BorderRadius corners) =>
      picture.path != null
          ? ClipRRect(
              borderRadius: corners,
              child: Image.file(File(picture.path!),
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover))
          : LavkooPhotoWidget(
              url: picture.address ?? '',
              width: double.infinity,
              height: double.infinity,
              corners: corners);

  Widget _nameLine(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _hangsBelow + 14),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
              start: 14 + _plate + 14, top: 10, end: 4),
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      LavkooNameText(
                          name.trim().isEmpty
                              ? getTranslated('shop_name', context)!
                              : name,
                          maxLines: LavkooLetters.areLarge(context) ? 3 : 2,
                          style: LavkooType.words(
                                  20,
                                  FontWeight.w800,
                                  name.trim().isEmpty
                                      ? LavkooPalette.dark.mutedText
                                      : LavkooPalette.dark.text)
                              .copyWith(height: 1.3)),
                      if (note?.isNotEmpty ?? false)
                        Text(note!,
                            style: LavkooType.note.copyWith(
                                color: LavkooPalette.dark.secondText)),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ]),
        ),
      );
}

/// A picture of the front that is changed by touching it, with the mark of a camera on it.
class _Picked extends StatelessWidget {
  const _Picked(
      {required this.onPick,
      required this.name,
      required this.at,
      required this.child});

  final VoidCallback? onPick;
  final String name;
  final AlignmentGeometry at;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (onPick == null) return child;

    return LavkooPressWidget(
      onTap: onPick,
      label:
          '${getTranslated('edit', context)}: ${getTranslated(name, context)}',
      child: Stack(children: <Widget>[
        child,
        Positioned.fill(
          child: Align(
            alignment: at,
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: LavkooPalette.light.surface, shape: BoxShape.circle),
              child: Icon(Icons.photo_camera_outlined,
                  size: 17, color: LavkooPalette.light.primary),
            ),
          ),
        ),
      ]),
    );
  }
}
