import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The pictures of our own, one meaning each.
enum LavkooScene {
  bagEmpty('bag_empty'),
  bagFull('bag_full'),
  bell('bell'),
  bottleEmpty('bottle_empty'),
  bottleFull('bottle_full'),
  bottleLow('bottle_low'),
  candleOut('candle_out'),
  card('card'),
  chat('chat'),
  door('door'),
  gift('gift'),
  heart('heart'),
  hourglass('hourglass'),
  lipstickChart('lipstick_chart'),
  lock('lock'),
  megaphone('megaphone'),
  parcel('parcel'),
  parcelOpen('parcel_open'),
  pin('pin'),
  receipt('receipt'),
  rings('rings'),
  ringsApart('rings_apart'),
  searchNone('search_none'),
  shelf('shelf'),
  star('star'),
  ticket('ticket'),
  van('van');

  const LavkooScene(this._name);

  final String _name;

  String get asset => 'assets/scenes/$_name.webp';
}

/// One picture on its own light. It says nothing by itself: the words stand under it.
class LavkooSceneWidget extends StatelessWidget {
  const LavkooSceneWidget(this.scene, {super.key, this.size = 156});

  final LavkooScene scene;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LavkooSceneLight(
        size: size,
        child: Image.asset(scene.asset,
            width: size,
            height: size,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            cacheWidth:
                (size * MediaQuery.devicePixelRatioOf(context)).round()),
      ),
    );
  }
}

/// The lamp a picture stands in.
class LavkooSceneLight extends StatelessWidget {
  const LavkooSceneLight({super.key, required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Color light = LavkooLight.of(context).fieldAbove;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          stops: const <double>[0, .5, 1],
          colors: <Color>[
            light.withValues(alpha: light.a * 1.6 > 1 ? 1 : light.a * 1.6),
            light.withValues(alpha: light.a * .6),
            light.withValues(alpha: 0),
          ],
        ),
      ),
      child: SizedBox.square(dimension: size, child: Center(child: child)),
    );
  }
}

/// The pictures that move: their frames side by side in one row.
enum LavkooStrip {
  ringsLink('rings_link', 17, Size(351, 212), Duration(seconds: 1)),
  parcelPack('parcel_pack', 20, Size(256, 240), Duration(milliseconds: 1300)),
  doorOpen('door_open', 18, Size(227, 240), Duration(milliseconds: 900)),
  sandTurn('sand_turn', 18, Size(239, 240), Duration(milliseconds: 1800)),
  vanDrive('van_drive', 12, Size(333, 200), Duration(milliseconds: 600)),
  bottleLevel('bottle_level', 13, Size(112, 280), Duration.zero);

  const LavkooStrip(this._name, this.frames, this.frame, this.duration);

  final String _name;
  final int frames;
  final Size frame;
  final Duration duration;

  String get asset => 'assets/scenes/$_name-strip.webp';
}

/// Plays a strip once and stands on its last frame, or shows it at [level] without playing. A strip that
/// goes round ([rounds] more than one) is for something that is really happening, and stops too. With
/// reduced motion only the last frame is seen.
class LavkooStripWidget extends StatefulWidget {
  const LavkooStripWidget(
    this.strip, {
    super.key,
    this.height = 150,
    this.rounds = 1,
    this.level,
  });

  final LavkooStrip strip;
  final double height;
  final int rounds;
  final double? level;

  @override
  State<LavkooStripWidget> createState() => _LavkooStripWidgetState();
}

class _LavkooStripWidgetState extends State<LavkooStripWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _way = AnimationController(
      vsync: this, duration: widget.strip.duration * widget.rounds);
  ImageStream? _coming;
  ui.Image? _row;
  late final ImageStreamListener _arrival =
      ImageStreamListener((ImageInfo info, bool isAtOnce) {
    if (!mounted) return info.dispose();
    setState(() {
      _row?.dispose();
      _row = info.image.clone();
    });
    info.dispose();
    _play();
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_coming != null) return;
    _coming = AssetImage(widget.strip.asset)
        .resolve(createLocalImageConfiguration(context))
      ..addListener(_arrival);
  }

  void _play() {
    if (widget.level != null || LavkooMotion.isReducedByDevice(context)) {
      _way.value = 1;
    } else {
      _way.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _coming?.removeListener(_arrival);
    _row?.dispose();
    _way.dispose();
    super.dispose();
  }

  int _frameAt(double way) {
    final LavkooStrip strip = widget.strip;
    final double? level = widget.level;
    if (level != null) {
      return (level.clamp(0, 1) * (strip.frames - 1)).round();
    }
    if (way >= 1) return strip.frames - 1;
    return (way * widget.rounds * strip.frames).floor() % strip.frames;
  }

  @override
  Widget build(BuildContext context) {
    final Size frame = widget.strip.frame;
    final ui.Image? row = _row;

    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        width: widget.height * frame.width / frame.height,
        child: row == null
            ? null
            : AnimatedBuilder(
                animation: _way,
                builder: (BuildContext context, Widget? child) => CustomPaint(
                    painter: _Frame(
                        row: row,
                        index: _frameAt(_way.value),
                        frames: widget.strip.frames)),
              ),
      ),
    );
  }
}

class _Frame extends CustomPainter {
  const _Frame({required this.row, required this.index, required this.frames});

  final ui.Image row;
  final int index;
  final int frames;

  @override
  void paint(Canvas canvas, Size size) {
    final double wide = row.width / frames;
    canvas.drawImageRect(
        row,
        Rect.fromLTWH(wide * index, 0, wide, row.height.toDouble()),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium);
  }

  @override
  bool shouldRepaint(_Frame old) => old.index != index || old.row != row;
}
