import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The pictures of a product as a row of arches on one board. The one in the middle is the largest, the others wait
/// beside it; a finger brings the next one forward, and a touch shows it over the whole screen.
class ProductGalleryWidget extends StatefulWidget {
  const ProductGalleryWidget({
    super.key,
    required this.urls,
    required this.isLit,
    this.travels,
  });

  final List<String> urls;

  /// Whether buyers see the product: over a hidden one the light is out.
  final bool isLit;
  final Object? travels;

  @override
  State<ProductGalleryWidget> createState() => _ProductGalleryWidgetState();
}

class _ProductGalleryWidgetState extends State<ProductGalleryWidget> {
  static const double _height = 212;
  static const double _width = 172;
  static const double _roomOfOne = 164;

  PageController? _pages;
  int _shown = 0;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _show(int index) {
    if (index == _shown) return;
    LavkooHaptics.selection();
    setState(() => _shown = index);
  }

  void _touch(int index) => index == _shown
      ? showLavkooPhotos(context, widget.urls, at: index)
      : _pages!.animateToPage(index,
          duration: LavkooMotion.of(context).duration,
          curve: LavkooMotion.travel);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      AnimatedOpacity(
        duration: LavkooMotion.of(context).duration,
        opacity: widget.isLit ? 1 : .42,
        child: SizedBox(
          height: _height,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) {
              _pages ??=
                  PageController(viewportFraction: _roomOfOne / room.maxWidth);

              return PageView.builder(
                controller: _pages,
                onPageChanged: _show,
                itemCount: widget.urls.length,
                itemBuilder: (_, int index) => _arch(index),
              );
            },
          ),
        ),
      ),
      _Board(color: palette.strongBorder, light: palette.accent),
      if (widget.urls.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 5,
              children: <Widget>[
                for (int index = 0; index < widget.urls.length; index++)
                  AnimatedContainer(
                    duration: LavkooMotion.of(context).duration,
                    width: index == _shown ? 20 : 6,
                    height: 4,
                    decoration: BoxDecoration(
                        color: index == _shown
                            ? palette.accent
                            : palette.strongBorder,
                        borderRadius: BorderRadius.circular(2)),
                  ),
              ]),
        ),
    ]);
  }

  Widget _arch(int index) => AnimatedBuilder(
        animation: _pages!,
        builder: (_, Widget? photo) {
          final double middle = _pages!.position.haveDimensions
              ? _pages!.page ?? 0
              : _shown.toDouble();
          final double away = (middle - index).abs().clamp(0, 1).toDouble();

          return Opacity(
            opacity: 1 - away * .5,
            child: Transform.scale(
                scale: 1 - away * .3,
                alignment: Alignment.bottomCenter,
                child: photo),
          );
        },
        child: Align(
          alignment: Alignment.bottomCenter,
          child: OverflowBox(
            maxWidth: _width,
            alignment: Alignment.bottomCenter,
            child: LavkooPressWidget(
              onTap: () => _touch(index),
              label:
                  '${getTranslated('image', context)} ${index + 1} / ${widget.urls.length}',
              child: LavkooPhotoWidget(
                url: widget.urls[index],
                width: _width,
                height: _height,
                corners: const BorderRadius.vertical(
                    top: Radius.circular(_width / 2),
                    bottom: Radius.circular(4)),
                travels: index == 0 ? widget.travels : null,
              ),
            ),
          ),
        ),
      );
}

/// What the pictures stand on, brightest where the light falls.
class _Board extends StatelessWidget {
  const _Board({required this.color, required this.light});

  final Color color;
  final Color light;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 18,
        child: Column(children: <Widget>[
          Container(
            height: 1.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: <Color>[
                color.withValues(alpha: 0),
                light,
                color.withValues(alpha: 0),
              ]),
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 5,
                  colors: <Color>[
                    light.withValues(alpha: .16),
                    light.withValues(alpha: 0),
                  ],
                ),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ]),
      );
}
