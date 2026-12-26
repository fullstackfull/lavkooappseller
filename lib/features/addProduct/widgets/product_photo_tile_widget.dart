import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The place of one picture of a product: empty until it is touched, then the picture with what can be
/// done about it on its corner.
class ProductPhotoTileWidget extends StatelessWidget {
  const ProductPhotoTileWidget({
    super.key,
    required this.label,
    required this.onPick,
    this.picture,
    this.onRemove,
    this.dot,
  });

  final String label;
  final VoidCallback onPick;

  /// The picture, where there is one.
  final Widget? picture;

  /// Where it is given the picture is taken away, otherwise another one is put in its place.
  final VoidCallback? onRemove;

  /// The colour of the product this picture is of.
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AspectRatio(
      aspectRatio: 1,
      child: Stack(fit: StackFit.expand, children: <Widget>[
        picture == null ? _empty(palette) : _filled(palette),
        if (dot != null)
          PositionedDirectional(
            top: 8,
            start: 8,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                  color: dot,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.surface, width: 2),
                  boxShadow: <BoxShadow>[
                    BoxShadow(color: palette.border, spreadRadius: 1)
                  ]),
            ),
          ),
        if (picture != null)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: IconButton(
              tooltip:
                  getTranslated(onRemove == null ? 'edit' : 'delete', context),
              onPressed: onRemove ?? onPick,
              icon: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                    color: palette.surface, shape: BoxShape.circle),
                child: Icon(
                    onRemove == null
                        ? Icons.edit_outlined
                        : Icons.delete_outline_rounded,
                    size: 17,
                    color: onRemove == null ? palette.primary : palette.error),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _filled(LavkooPalette palette) => DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          border: Border.all(color: palette.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          child: InkWell(
              onTap: onRemove == null ? onPick : null,
              child: SizedBox.expand(child: picture)),
        ),
      );

  Widget _empty(LavkooPalette palette) => Semantics(
        button: true,
        child: InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              dashPattern: const <double>[5, 5],
              color: palette.mutedText,
              radius: const Radius.circular(LavkooShape.inner),
              padding: EdgeInsets.zero,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child:
                    Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Icon(Icons.add_photo_alternate_outlined,
                      size: 26, color: palette.primary),
                  const SizedBox(height: 4),
                  Text(label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: robotoMedium.copyWith(
                          fontSize: 12.5, height: 1.3, color: palette.primary)),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// The pictures of a product side by side, three to a line.
class ProductPhotosWidget extends StatelessWidget {
  const ProductPhotosWidget({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: children,
      );
}
