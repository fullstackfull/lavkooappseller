import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/playing_time.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A sound drawn as a wave that lights up as far as it has been heard. A finger on the wave goes there.
class AudioPreview extends StatefulWidget {
  const AudioPreview({super.key, required this.url, required this.fileName});

  final String url;
  final String fileName;

  @override
  State<AudioPreview> createState() => _AudioPreviewState();
}

class _AudioPreviewState extends State<AudioPreview> {
  final AudioPlayer _player = AudioPlayer();
  late final List<StreamSubscription<void>> _heard;

  bool _isPlaying = false;

  /// Asked for, and nothing of it is there to be heard yet.
  bool _isOnItsWay = false;
  bool _cannotBePlayed = false;
  Duration _whole = Duration.zero;
  Duration _at = Duration.zero;

  @override
  void initState() {
    super.initState();
    _heard = <StreamSubscription<void>>[
      _hear(_player.onPlayerStateChanged,
          (PlayerState state) => _isPlaying = state == PlayerState.playing),
      _hear(_player.onDurationChanged, (Duration whole) => _whole = whole),
      _hear(_player.onPositionChanged, (Duration at) => _at = at),
      _hear(_player.onPlayerComplete, (_) => _at = Duration.zero),
    ];
  }

  /// A sound that breaks off tells so to everybody who listens.
  StreamSubscription<void> _hear<T>(Stream<T> told, ValueChanged<T> keep) =>
      told.listen((T now) => setState(() => keep(now)),
          onError: (_) => setState(() => _cannotBePlayed = true));

  @override
  void dispose() {
    for (final StreamSubscription<void> one in _heard) {
      one.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _playOrPause() async {
    if (_isPlaying) return _player.pause();
    setState(() => _isOnItsWay = true);
    try {
      await _player.play(UrlSource(widget.url));
    } on Exception {
      _cannotBePlayed = true;
    }
    if (mounted) setState(() => _isOnItsWay = false);
  }

  void _goTo(double part) {
    if (_whole == Duration.zero) return;
    final Duration there = _whole * part.clamp(0, 1).toDouble();
    setState(() => _at = there);
    _player.seek(there);
  }

  /// One tenth of it at a time for whoever moves it without a finger on the wave.
  static const double _step = .1;

  double _further(double by) => (_part + by).clamp(0, 1).toDouble();

  double get _part => _whole == Duration.zero
      ? 0
      : (_at.inMilliseconds / _whole.inMilliseconds).clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: widget.fileName,
      child: _cannotBePlayed
          ? LavkooEmptyWidget(
              scene: LavkooScene.candleOut,
              title: getTranslated('sound_cannot_be_played', context)!)
          : _wave(palette),
    );
  }

  Widget _wave(LavkooPalette palette) => Column(children: <Widget>[
        Semantics(
          slider: true,
          label: getTranslated('place_in_the_sound', context),
          value: playingTime(_at),
          increasedValue: playingTime(_whole * _further(_step)),
          decreasedValue: playingTime(_whole * _further(-_step)),
          onIncrease: () => _goTo(_further(_step)),
          onDecrease: () => _goTo(_further(-_step)),
          child: LayoutBuilder(
            builder: (_, BoxConstraints room) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (TapDownDetails touch) =>
                  _goTo(touch.localPosition.dx / room.maxWidth),
              onHorizontalDragUpdate: (DragUpdateDetails touch) =>
                  _goTo(touch.localPosition.dx / room.maxWidth),
              child: CustomPaint(
                size: Size(room.maxWidth, 96),
                painter: _Wave(
                    seed: widget.url.hashCode,
                    heard: _part,
                    lit: palette.accent,
                    quiet: palette.strongFill),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(children: <Widget>[
            LavkooFigureText(playingTime(_at),
                size: 17, color: palette.text, weight: 500),
            const Spacer(),
            if (_whole > Duration.zero)
              LavkooFigureText(playingTime(_whole),
                  size: 17, color: palette.mutedText, weight: 500),
          ]),
        ),
        const SizedBox(height: 6),
        LavkooRoundButtonWidget(
          icon: _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          label: getTranslated(_isPlaying ? 'pause' : 'play', context)!,
          look: LavkooRoundLook.lamp,
          size: 72,
          isBusy: _isOnItsWay,
          onTap: _playOrPause,
        ),
        const SizedBox(height: 8),
      ]);
}

/// Always the same wave for the same sound; it runs from the left, as a scale of time does.
class _Wave extends CustomPainter {
  const _Wave({
    required this.seed,
    required this.heard,
    required this.lit,
    required this.quiet,
  });

  final int seed;
  final double heard;
  final Color lit;
  final Color quiet;

  static const double _bar = 4;
  static const double _step = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random chance = math.Random(seed);
    final int bars = (size.width / _step).floor();
    for (int bar = 0; bar < bars; bar++) {
      final double swell = .45 + .55 * math.sin(bar / bars * math.pi);
      final double height =
          size.height * swell * (.2 + .8 * chance.nextDouble());
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(
                bar * _step, (size.height - height) / 2, _bar, height),
            const Radius.circular(_bar / 2)),
        Paint()..color = bar < heard * bars ? lit : quiet,
      );
    }
  }

  @override
  bool shouldRepaint(_Wave old) =>
      old.heard != heard || old.lit != lit || old.quiet != quiet;
}
