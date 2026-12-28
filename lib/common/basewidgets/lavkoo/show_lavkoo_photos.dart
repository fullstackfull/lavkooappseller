import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

/// Shows photographs large in a dark room, one beside the other, beginning with the [at]th. Two fingers
/// draw one apart, two touches bring it near; the cross, the way back and a pull downwards close them.
Future<void> showLavkooPhotos(BuildContext context, List<String> urls,
        {int at = 0}) =>
    showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierColor: Colors.transparent,
      builder: (_) => _Photos(urls: urls, at: at.clamp(0, urls.length - 1)),
    );

class _Photos extends StatefulWidget {
  const _Photos({required this.urls, required this.at});

  final List<String> urls;
  final int at;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> with SingleTickerProviderStateMixin {
  /// How far down it is pulled before letting go closes it.
  static const double _farEnough = 120;

  late final PageController _pages = PageController(initialPage: widget.at);
  late final AnimationController _pulled =
      AnimationController.unbounded(vsync: this);
  late int _shown = widget.at;
  bool _isNear = false;

  @override
  void dispose() {
    _pages.dispose();
    _pulled.dispose();
    super.dispose();
  }

  void _pull(DragUpdateDetails finger) =>
      _pulled.value = (_pulled.value + finger.primaryDelta!).clamp(0, 600);

  void _letGo(DragEndDetails finger) {
    if (_pulled.value > _farEnough || (finger.primaryVelocity ?? 0) > 900) {
      Navigator.of(context).pop();
    } else if (LavkooMotion.isReducedByDevice(context)) {
      _pulled.value = 0;
    } else {
      _pulled.follow(0, LavkooMotion.following(16));
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
        data:
            lavkooTheme(Brightness.dark, languageCode: LavkooType.languageCode),
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return AnimatedBuilder(
            animation: _pulled,
            builder: (BuildContext context, Widget? photos) => Material(
              color: palette.background.withValues(
                  alpha: (.97 - _pulled.value / 700).clamp(.2, .97)),
              child: Stack(children: <Widget>[
                Transform.translate(
                    offset: Offset(0, _pulled.value), child: photos),
                SafeArea(child: _head(context, palette)),
              ]),
            ),
            child: GestureDetector(
              onVerticalDragUpdate: _isNear ? null : _pull,
              onVerticalDragEnd: _isNear ? null : _letGo,
              child: PageView.builder(
                controller: _pages,
                physics: _isNear ? const NeverScrollableScrollPhysics() : null,
                itemCount: widget.urls.length,
                onPageChanged: (int page) => setState(() => _shown = page),
                itemBuilder: (_, int index) => _Near(
                  url: widget.urls[index],
                  onNear: (bool isNear) => setState(() => _isNear = isNear),
                ),
              ),
            ),
          );
        }),
      );

  Widget _head(BuildContext context, LavkooPalette palette) => Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: <Widget>[
          LavkooRoundButtonWidget(
            icon: Icons.close_rounded,
            label: MaterialLocalizations.of(context).closeButtonTooltip,
            onTap: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          if (widget.urls.length > 1)
            Text('${_shown + 1} / ${widget.urls.length}',
                textDirection: TextDirection.ltr,
                style: LavkooType.figure(17,
                    weight: 450, color: palette.secondText)),
          const SizedBox(width: 8),
        ]),
      );
}

/// One photograph that can be brought nearer.
class _Near extends StatefulWidget {
  const _Near({required this.url, required this.onNear});

  final String url;
  final ValueChanged<bool> onNear;

  @override
  State<_Near> createState() => _NearState();
}

class _NearState extends State<_Near> {
  static const double _near = 2.5;

  final TransformationController _view = TransformationController();
  Offset _touched = Offset.zero;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  bool get _isNear => _view.value.getMaxScaleOnAxis() > 1.01;

  void _tell([Object? _]) => widget.onNear(_isNear);

  void _bringNear() {
    _view.value = _isNear
        ? Matrix4.identity()
        : (Matrix4.identity()
          ..translateByDouble(
              -_touched.dx * (_near - 1), -_touched.dy * (_near - 1), 0, 1)
          ..scaleByDouble(_near, _near, 1, 1));
    _tell();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onDoubleTapDown: (TapDownDetails finger) =>
            _touched = finger.localPosition,
        onDoubleTap: _bringNear,
        child: InteractiveViewer(
          transformationController: _view,
          maxScale: 4,
          onInteractionEnd: _tell,
          child: SizedBox.expand(
            child: CustomImageWidget(image: widget.url, fit: BoxFit.contain),
          ),
        ),
      );
}
