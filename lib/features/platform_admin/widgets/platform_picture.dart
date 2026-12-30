import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_fits_text_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/helper/only_https.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// A picture of the shop. The address is the server's, which for a picture of a theme names no host of its own.
class PlatformPicture extends StatelessWidget {
  const PlatformPicture(
      {super.key,
      required this.address,
      this.size = 56,
      this.width,
      this.fit = BoxFit.cover,
      this.isBare = false});

  final String? address;
  final double size;
  final double? width;
  final BoxFit fit;

  /// Without a frame of its own, where it hangs in one.
  final bool isBare;

  static String? addressOf(String? given) => given == null || given.isEmpty
      ? null
      : given.startsWith('/')
          ? '${AppConstants.baseUrl}$given'
          : given;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? address = addressOf(this.address);
    final Widget none = Center(
        child: Icon(Icons.image_outlined, size: 24, color: palette.mutedText));

    return ExcludeSemantics(
      child: Container(
        width: width ?? size,
        height: size,
        clipBehavior: isBare ? Clip.none : Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius:
              isBare ? null : BorderRadius.circular(LavkooShape.inner),
          border: isBare ? null : Border.all(color: palette.border),
        ),
        child: address == null
            ? none
            : Image.network(onlyHttps(address),
                fit: fit, errorBuilder: (_, __, ___) => none),
      ),
    );
  }
}

/// The screen a picture is made for, which its field is drawn as.
enum PlatformScreen { wide, phone }

/// A picture of a form: the one just chosen, else the one the server has, else a place to add one.
class PlatformPictureField extends StatelessWidget {
  const PlatformPictureField({
    super.key,
    required this.name,
    required this.onPick,
    this.picked,
    this.address,
    this.note,
    this.error,
    this.fits,
    this.onRemove,
    this.isRequired = false,
    this.screen,
  });

  final String name;
  final VoidCallback? onPick;
  final PlatformPickedPicture? picked;
  final String? address;
  final String? note;
  final String? error;

  /// What the server takes here, and what looks best.
  final MediaSpecification? fits;
  final VoidCallback? onRemove;
  final bool isRequired;
  final PlatformScreen? screen;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final PlatformPickedPicture? picked = this.picked;
    final bool isGiven = picked != null || (address?.isNotEmpty ?? false);

    return LavkooFieldWidget(
      name: name,
      isRequired: isRequired,
      fault: error,
      note: note,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              button: true,
              label: name,
              child: InkWell(
                onTap: onPick,
                borderRadius: BorderRadius.circular(LavkooShape.photo),
                child: _Screen(
                  screen: screen,
                  isFilled: isGiven,
                  isFaulty: error != null,
                  child: picked != null
                      ? Image.memory(picked.bytes, fit: BoxFit.contain)
                      : isGiven
                          ? PlatformPicture(
                              address: address,
                              size: double.infinity,
                              width: double.infinity,
                              fit: BoxFit.contain,
                              isBare: true)
                          : Center(
                              child: Icon(Icons.add_photo_alternate_outlined,
                                  size: 32, color: palette.accent)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
              TextButton.icon(
                style: platformActionStyle(context),
                onPressed: onPick,
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(getTranslated(
                    isGiven
                        ? 'platform_admin_change_picture'
                        : 'platform_admin_choose_picture',
                    context)!),
              ),
              if (isGiven && onRemove != null)
                TextButton.icon(
                  style: platformActionStyle(context, color: palette.error),
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(
                      getTranslated('platform_admin_remove_picture', context)!),
                ),
            ]),
            if (fits != null)
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: MediaFitsTextWidget(fits!)),
          ]),
    );
  }
}

/// The glass a picture is held in: a wide screen on its foot, a phone, or a plain sheet. A dotted edge waits for one.
class _Screen extends StatelessWidget {
  const _Screen(
      {required this.screen,
      required this.isFilled,
      required this.isFaulty,
      required this.child});

  final PlatformScreen? screen;
  final bool isFilled;
  final bool isFaulty;
  final Widget child;

  static const double _foot = 14;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isPhone = screen == PlatformScreen.phone;
    final bool isWide = screen == PlatformScreen.wide;
    final double corner = isPhone ? 22 : LavkooShape.photo;

    return CustomPaint(
      painter: _Glass(
        edge: isFaulty
            ? palette.error
            : isFilled
                ? palette.strongBorder
                : palette.badge,
        isBroken: !isFilled,
        glass: palette.surfaceAlt,
        corner: corner,
        foot: isWide ? _foot : 0,
      ),
      child: Container(
        height: isPhone ? 190 : 160,
        width: isPhone ? 112 : double.infinity,
        padding: EdgeInsets.fromLTRB(6, 6, 6, isWide ? _foot + 6 : 6),
        child: ClipRRect(
            borderRadius: BorderRadius.circular(corner - 5), child: child),
      ),
    );
  }
}

class _Glass extends CustomPainter {
  const _Glass(
      {required this.edge,
      required this.isBroken,
      required this.glass,
      required this.corner,
      required this.foot});

  final Color edge;
  final bool isBroken;
  final Color glass;
  final double corner;

  /// How high the foot is a wide screen stands on.
  final double foot;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect sheet = RRect.fromRectAndRadius(
        Rect.fromLTWH(.75, .75, size.width - 1.5, size.height - foot - 1.5),
        Radius.circular(corner));
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = edge;
    canvas.drawRRect(sheet, Paint()..color = glass);
    if (isBroken) {
      LavkooTexture.broken(canvas, Path()..addRRect(sheet), edge);
    } else {
      canvas.drawRRect(sheet, line);
    }
    if (foot > 0) {
      final double middle = size.width / 2;
      canvas.drawLine(Offset(middle, size.height - foot),
          Offset(middle, size.height - 2), line);
      canvas.drawLine(Offset(middle - 34, size.height - 2),
          Offset(middle + 34, size.height - 2), line);
    }
  }

  @override
  bool shouldRepaint(_Glass old) =>
      old.edge != edge || old.isBroken != isBroken || old.glass != glass;
}
