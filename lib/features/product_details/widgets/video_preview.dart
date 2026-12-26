import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/preview_frame_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:video_player/video_player.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class VideoPreview extends StatefulWidget {
  final String url;
  final String fileName;
  const VideoPreview({super.key, required this.url, required this.fileName});

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );

    _controller.addListener(() {
      setState(() {});
    });
    _controller.setLooping(true);
    _controller.initialize();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }


  void _toggleFullScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FullScreenVideoPlayer(controller: _controller)),
    );
  }


  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isPlaying = _controller.value.isPlaying;

    return PreviewFrameWidget(
      title: widget.fileName,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          child: AspectRatio(
            aspectRatio: _controller.value.isInitialized ? _controller.value.aspectRatio : 16 / 9,
            child: _controller.value.isInitialized ? VideoPlayer(_controller) : const Center(child: CircularProgressIndicator()),
          ),
        ),
        Row(children: [
          IconButton(
            tooltip: getTranslated(isPlaying ? 'pause' : 'play', context),
            onPressed: () => setState(() => isPlaying ? _controller.pause() : _controller.play()),
            icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 30, color: palette.primary),
          ),
          Expanded(
            child: VideoProgressIndicator(
              _controller,
              allowScrubbing: true,
              colors: VideoProgressColors(backgroundColor: palette.surfaceAlt, playedColor: palette.primary, bufferedColor: palette.border),
            ),
          ),
          IconButton(
            tooltip: getTranslated('full_screen', context),
            onPressed: () => _toggleFullScreen(context),
            icon: Icon(Icons.fullscreen_rounded, size: 28, color: palette.primary),
          ),
        ]),
      ]),
    );
  }
}

class FullScreenVideoPlayer extends StatelessWidget {
  final VideoPlayerController controller;

  const FullScreenVideoPlayer({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: AspectRatio(aspectRatio: controller.value.aspectRatio, child: VideoPlayer(controller))),
      floatingActionButton: FloatingActionButton(
        tooltip: getTranslated('close', context),
        backgroundColor: palette.surface,
        foregroundColor: palette.primary,
        onPressed: () => Navigator.pop(context),
        child: const Icon(Icons.fullscreen_exit_rounded),
      ),
    );
  }
}
