import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/file_not_shown_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/playing_line_widget.dart';
import 'package:syriacosmeticsmanger/helper/only_https.dart';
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
  late VideoPlayerController _film;
  bool _couldNotBeOpened = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final VideoPlayerController film = _film = VideoPlayerController.networkUrl(
      Uri.parse(onlyHttps(widget.url)),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    )..setLooping(true);
    try {
      await film.initialize();
    } on Exception {
      if (mounted && film == _film) setState(() => _couldNotBeOpened = true);
    }
  }

  void _tryAgain() {
    _film.dispose();
    setState(() {
      _couldNotBeOpened = false;
      _open();
    });
  }

  @override
  void dispose() {
    _film.dispose();
    super.dispose();
  }

  void _fillTheScreen() => Navigator.push(
      context,
      MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => FullScreenVideoPlayer(controller: _film)));

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: widget.fileName,
        child: ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: _film,
          // One that breaks off while it plays tells so itself.
          builder: (BuildContext context, VideoPlayerValue now, _) =>
              _couldNotBeOpened || now.hasError
                  ? FileNotShownWidget(
                      getTranslated('film_cannot_be_shown', context)!,
                      again: _tryAgain)
                  : _playing(context, now),
        ),
      );

  Widget _playing(BuildContext context, VideoPlayerValue now) =>
      Column(children: <Widget>[
        _Frame(film: _film, now: now),
        const SizedBox(height: 10),
        PlayingLineWidget(
          at: now.position,
          whole: now.duration,
          goTo: _film.seekTo,
          palette: LavkooPalette.of(context),
          end: LavkooRoundButtonWidget(
            icon: Icons.fullscreen_rounded,
            label: getTranslated('full_screen', context)!,
            onTap: now.isInitialized ? _fillTheScreen : null,
          ),
        ),
      ]);
}

/// The film at its own shape. One that stands upright stays low enough for its line to be seen under it.
class _Frame extends StatelessWidget {
  const _Frame({required this.film, required this.now});

  final VideoPlayerController film;
  final VideoPlayerValue now;

  static const double _partOfTheScreen = .56;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * _partOfTheScreen),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LavkooShape.card),
          child: AspectRatio(
            aspectRatio: now.isInitialized ? now.aspectRatio : 16 / 9,
            child: ColoredBox(
              color: LavkooPalette.dark.background,
              child: now.isInitialized
                  ? GestureDetector(
                      onTap: now.isPlaying ? film.pause : film.play,
                      child: Stack(alignment: Alignment.center, children: [
                        VideoPlayer(film),
                        _PlayButton(film: film, now: now),
                      ]),
                    )
                  : Center(
                      child: LavkooBusyMarkWidget(
                          size: 40, color: LavkooPalette.dark.accent)),
            ),
          ),
        ),
      );
}

/// Stands on the film as long as it stands still, and leaves the picture alone while it runs.
class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.film, required this.now});

  final VideoPlayerController film;
  final VideoPlayerValue now;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        duration: LavkooMotion.of(context).duration,
        opacity: now.isPlaying ? 0 : 1,
        alwaysIncludeSemantics: true,
        child: LavkooRoundButtonWidget(
          icon: now.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          label: getTranslated(now.isPlaying ? 'pause' : 'play', context)!,
          look: LavkooRoundLook.lamp,
          size: 72,
          onTap: now.isPlaying ? film.pause : film.play,
        ),
      );
}

/// The film and nothing else. It turns the way it was filmed; a touch brings its line and its buttons, and playing on takes
/// them away again.
class FullScreenVideoPlayer extends StatefulWidget {
  const FullScreenVideoPlayer({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  bool _isAsked = false;

  VideoPlayerController get _film => widget.controller;

  @override
  void initState() {
    super.initState();
    _film.addListener(_goBackWhenItBreaksOff);
    if (_film.value.aspectRatio > 1) {
      SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  /// The sheet under it says what happened and offers a second try.
  void _goBackWhenItBreaksOff() {
    if (_film.value.hasError) Navigator.pop(context);
  }

  @override
  void dispose() {
    _film.removeListener(_goBackWhenItBreaksOff);
    SystemChrome.setPreferredOrientations(const <DeviceOrientation>[]);
    super.dispose();
  }

  void _playOrPause() {
    _film.value.isPlaying ? _film.pause() : _film.play();
    setState(() => _isAsked = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: _film,
          builder: (BuildContext context, VideoPlayerValue now, _) {
            final bool isShown = !now.isPlaying ||
                _isAsked ||
                MediaQuery.accessibleNavigationOf(context);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _isAsked = !_isAsked),
              child: Stack(
                  alignment: Alignment.center,
                  fit: StackFit.expand,
                  children: <Widget>[
                    Center(
                      child: AspectRatio(
                          aspectRatio: now.aspectRatio,
                          child: VideoPlayer(_film)),
                    ),
                    IgnorePointer(
                      ignoring: !isShown,
                      child: AnimatedOpacity(
                        duration: LavkooMotion.of(context).duration,
                        opacity: isShown ? 1 : 0,
                        child: _over(context, now),
                      ),
                    ),
                  ]),
            );
          },
        ),
      );

  Widget _over(BuildContext context, VideoPlayerValue now) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Colors.transparent, Color(0xCC000000)],
            stops: <double>[.55, 1],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Stack(alignment: Alignment.center, children: <Widget>[
              LavkooRoundButtonWidget(
                icon: now.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                label:
                    getTranslated(now.isPlaying ? 'pause' : 'play', context)!,
                look: LavkooRoundLook.lamp,
                size: 72,
                onTap: _playOrPause,
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: PlayingLineWidget(
                  at: now.position,
                  whole: now.duration,
                  goTo: _film.seekTo,
                  palette: LavkooPalette.dark,
                  end: LavkooRoundButtonWidget(
                    icon: Icons.fullscreen_exit_rounded,
                    label: getTranslated('close', context)!,
                    look: LavkooRoundLook.dark,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
}
