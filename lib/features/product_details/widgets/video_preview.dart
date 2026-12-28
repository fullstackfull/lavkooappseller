import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/playing_time.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:video_player/video_player.dart';

/// A film in its own frame: a touch on it starts or stops it, and it can fill the whole screen.
class VideoPreview extends StatefulWidget {
  const VideoPreview({super.key, required this.url, required this.fileName});

  final String url;
  final String fileName;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  late final VideoPlayerController _film = VideoPlayerController.networkUrl(
    Uri.parse(widget.url),
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );
  bool _cannotBeShown = false;

  @override
  void initState() {
    super.initState();
    _film.setLooping(true);
    _open();
  }

  Future<void> _open() async {
    try {
      await _film.initialize();
    } on Exception {
      _cannotBeShown = true;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _film.dispose();
    super.dispose();
  }

  void _fillTheScreen() => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) => FullScreenVideoPlayer(controller: _film)));

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: widget.fileName,
        child: _cannotBeShown
            ? LavkooEmptyWidget(
                scene: LavkooScene.candleOut,
                title: getTranslated('film_cannot_be_shown', context)!)
            : ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: _film,
                builder: (BuildContext context, VideoPlayerValue now, _) =>
                    Column(children: <Widget>[
                  _Frame(film: _film, now: now),
                  const SizedBox(height: 12),
                  _controls(context, now),
                ]),
              ),
      );

  Widget _controls(BuildContext context, VideoPlayerValue now) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: <Widget>[
        LavkooFigureText(playingTime(now.position),
            size: 16, color: palette.text, weight: 500),
        const SizedBox(width: 10),
        Expanded(
          child: VideoProgressIndicator(
            _film,
            allowScrubbing: true,
            padding: const EdgeInsets.symmetric(vertical: 20),
            colors: VideoProgressColors(
                backgroundColor: palette.strongFill,
                playedColor: palette.accent,
                bufferedColor: palette.strongBorder),
          ),
        ),
        const SizedBox(width: 10),
        LavkooFigureText(playingTime(now.duration),
            size: 16, color: palette.mutedText, weight: 500),
        const SizedBox(width: 6),
        LavkooRoundButtonWidget(
          icon: Icons.fullscreen_rounded,
          label: getTranslated('full_screen', context)!,
          onTap: _fillTheScreen,
        ),
      ]),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.film, required this.now});

  final VideoPlayerController film;
  final VideoPlayerValue now;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(LavkooShape.card),
        child: AspectRatio(
          aspectRatio: now.isInitialized ? now.aspectRatio : 16 / 9,
          child: ColoredBox(
            color: LavkooPalette.dark.background,
            child: now.isInitialized
                ? GestureDetector(
                    onTap: now.isPlaying ? film.pause : film.play,
                    child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          VideoPlayer(film),
                          AnimatedOpacity(
                            duration: LavkooMotion.of(context).duration,
                            opacity: now.isPlaying ? 0 : 1,
                            child: LavkooRoundButtonWidget(
                              icon: Icons.play_arrow_rounded,
                              label: getTranslated(
                                  now.isPlaying ? 'pause' : 'play', context)!,
                              look: LavkooRoundLook.lamp,
                              size: 72,
                              onTap: now.isPlaying ? film.pause : film.play,
                            ),
                          ),
                        ]),
                  )
                : Center(
                    child: LavkooBusyMarkWidget(
                        size: 40, color: LavkooPalette.dark.accent)),
          ),
        ),
      );
}

class FullScreenVideoPlayer extends StatelessWidget {
  const FullScreenVideoPlayer({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(children: <Widget>[
            Center(
              child: AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller)),
            ),
            PositionedDirectional(
              top: 8,
              end: 12,
              child: LavkooRoundButtonWidget(
                icon: Icons.fullscreen_exit_rounded,
                label: getTranslated('close', context)!,
                look: LavkooRoundLook.dark,
                onTap: () => Navigator.pop(context),
              ),
            ),
          ]),
        ),
      );
}
