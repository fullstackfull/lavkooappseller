import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_fits_text_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A picture of the shop. The address is the server's, which for a picture of a theme names no host of its own.
class PlatformPicture extends StatelessWidget {
  const PlatformPicture(
      {super.key,
      required this.address,
      this.size = 56,
      this.width,
      this.fit = BoxFit.cover});

  final String? address;
  final double size;
  final double? width;
  final BoxFit fit;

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
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          border: Border.all(color: palette.border),
        ),
        child: address == null
            ? none
            : Image.network(address,
                fit: fit, errorBuilder: (_, __, ___) => none),
      ),
    );
  }
}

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

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final PlatformPickedPicture? picked = this.picked;
    final bool isGiven = picked != null || (address?.isNotEmpty ?? false);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('$name${isRequired ? ' *' : ''}',
                style:
                    robotoMedium.copyWith(fontSize: 13.5, color: palette.text)),
            const SizedBox(height: 7),
            Semantics(
              button: true,
              label: name,
              child: Material(
                color: palette.surfaceAlt,
                shape: LavkooShape.field(
                    error == null ? palette.border : palette.error),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPick,
                  child: SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: picked != null
                        ? Image.memory(picked.bytes, fit: BoxFit.contain)
                        : isGiven
                            ? PlatformPicture(
                                address: address,
                                size: 140,
                                width: double.infinity,
                                fit: BoxFit.contain)
                            : Center(
                                child: Icon(Icons.add_photo_alternate_outlined,
                                    size: 32, color: palette.primary)),
                  ),
                ),
              ),
            ),
            Wrap(spacing: 8, children: <Widget>[
              TextButton.icon(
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
                  onPressed: onRemove,
                  icon:
                      Icon(Icons.close_rounded, size: 18, color: palette.error),
                  label: Text(
                      getTranslated('platform_admin_remove_picture', context)!,
                      style: TextStyle(color: palette.error)),
                ),
            ]),
            if (fits != null) MediaFitsTextWidget(fits!),
            if (error != null || note != null)
              Text(error ?? note!,
                  style: robotoRegular.copyWith(
                      fontSize: 12.5,
                      height: 1.5,
                      color:
                          error == null ? palette.mutedText : palette.error)),
          ]),
    );
  }
}
