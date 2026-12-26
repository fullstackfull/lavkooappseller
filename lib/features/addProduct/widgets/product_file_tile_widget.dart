import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The place of a file: touch it to choose one, and its name once there is one.
class ProductFileTileWidget extends StatelessWidget {
  const ProductFileTileWidget({
    super.key,
    required this.label,
    required this.onPick,
    this.fileName,
    this.onRemove,
    this.isBusy = false,
  });

  final String label;
  final String? fileName;

  /// Null where a file that is there has to be taken away before another one is chosen.
  final VoidCallback? onPick;
  final VoidCallback? onRemove;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isThere = fileName != null;

    return Semantics(
      button: onPick != null,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.inner),
        onTap: onPick,
        child: _Edge(
          isThere: isThere,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: LavkooShape.touch),
            child: Row(children: <Widget>[
              Icon(
                  isThere
                      ? Icons.insert_drive_file_outlined
                      : Icons.upload_file_rounded,
                  size: 22,
                  color: palette.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(fileName ?? label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(
                        fontSize: 14,
                        height: 1.4,
                        color: isThere ? palette.text : palette.primary)),
              ),
              if (isBusy)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else if (isThere && onRemove != null)
                IconButton(
                  tooltip: getTranslated('delete', context),
                  onPressed: onRemove,
                  icon: Icon(Icons.delete_outline_rounded,
                      size: 21, color: palette.error),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Dashed while the place is empty, a plain line once something is in it.
class _Edge extends StatelessWidget {
  const _Edge({required this.isThere, required this.child});

  final bool isThere;
  final Widget child;

  static const EdgeInsetsGeometry _inside =
      EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6);

  @override
  Widget build(BuildContext context) {
    return isThere
        ? Container(
            padding: _inside,
            decoration: LavkooShape.paper(context, corner: LavkooShape.inner),
            child: child)
        : DottedBorder(
            options: RoundedRectDottedBorderOptions(
              dashPattern: const <double>[5, 5],
              color: LavkooPalette.of(context).mutedText,
              radius: const Radius.circular(LavkooShape.inner),
              padding: EdgeInsets.zero,
            ),
            child: Padding(padding: _inside, child: child),
          );
  }
}
