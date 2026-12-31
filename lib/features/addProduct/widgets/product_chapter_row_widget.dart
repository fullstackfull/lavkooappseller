import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapters.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_picture_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_rack_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One chapter by the side of the road: its mark, its name, what stands in it so far, and a glance at that.
class ProductChapterRowWidget extends StatelessWidget {
  const ProductChapterRowWidget({
    super.key,
    required this.draft,
    required this.chapter,
    required this.onOpen,
  });

  final ProductDraft draft;
  final ProductChapter chapter;
  final VoidCallback onOpen;

  static const double _mark = 44;

  bool get _isDone => draft.isDone(chapter);

  /// Something in it is wrong, and somebody has been there already.
  bool get _wantsAttention =>
      draft.hasFaults(chapter) && (!draft.isBlank || draft.wasVisited(chapter));

  @override
  Widget build(BuildContext context) => LavkooWaysideWidget(
        markSize: _mark,
        on: chapter == ProductChapter.values.last
            ? LavkooRoadOn.ends
            : _isDone
                ? LavkooRoadOn.travelled
                : LavkooRoadOn.ahead,
        mark: _circle(context),
        child: LavkooPressWidget(
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _mark),
            child: Row(children: <Widget>[
              Expanded(child: _words(context)),
              const SizedBox(width: 12),
              ExcludeSemantics(child: _glance(context)),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded,
                  size: 22, color: LavkooPalette.of(context).mutedText),
            ]),
          ),
        ),
      );

  Widget _circle(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (Color ground, Color ink) = _isDone
        ? (palette.successSoft, palette.success)
        : _wantsAttention
            ? (palette.warningSoft, palette.warning)
            : (palette.fill, palette.secondText);

    return AnimatedContainer(
      duration: LavkooMotion.of(context).duration,
      width: _mark,
      height: _mark,
      decoration: BoxDecoration(color: ground, shape: BoxShape.circle),
      child: AnimatedSwitcher(
        duration: LavkooMotion.of(context).duration,
        child: Icon(_isDone ? Icons.check_rounded : chapter.icon,
            key: ValueKey<bool>(_isDone), size: 21, color: ink),
      ),
    );
  }

  Widget _words(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(chapter.titleIn(context, draft),
            style: LavkooType.title.copyWith(color: palette.text)),
        const SizedBox(height: 2),
        Text(
            _wantsAttention
                ? draft.whatIsMissing(chapter, context)!
                : chapter.factIn(context, draft),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: LavkooType.note.copyWith(
                height: 1.4,
                color: _wantsAttention ? palette.warning : palette.mutedText)),
      ],
    );
  }

  Widget _glance(BuildContext context) => switch (chapter) {
        ProductChapter.basics => _bars(context),
        ProductChapter.pictures => _stack(<Widget>[
            for (final PictureSource picture in draft.furtherPictures.take(3))
              ProductPictureWidget(picture,
                  width: 34, height: 40, corners: _arch(34)),
          ], step: 20),
        ProductChapter.kinds => _stack(<Widget>[
            for (final ProductColors shade in draft.shades.take(4))
              ShadeDotWidget(shade: shade, size: 26),
          ], step: 16),
        ProductChapter.price => draft.isPhysical
            ? LavkooVesselWidget(
                product: draft.original?.id, left: draft.pieces, height: 46)
            : const SizedBox.shrink(),
        ProductChapter.search => const SizedBox.shrink(),
      };

  static BorderRadius _arch(double width) => BorderRadius.vertical(
      top: Radius.circular(width / 2), bottom: const Radius.circular(8));

  Widget _bars(BuildContext context) => draft.form.productCode.text.isEmpty
      ? const SizedBox.shrink()
      : BarcodeWidget(
          barcode: Barcode.code128(),
          data: draft.form.productCode.text,
          drawText: false,
          width: 46,
          height: 28,
          color: LavkooPalette.of(context).secondText,
          errorBuilder: (_, __) => const SizedBox.shrink(),
        );

  /// Each a little over the one before it.
  static Widget _stack(List<Widget> parts, {required double step}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final (int place, Widget part) in parts.indexed)
            Align(
                widthFactor: place == parts.length - 1 ? 1 : step / 34,
                alignment: AlignmentDirectional.centerStart,
                child: part),
        ],
      );
}
