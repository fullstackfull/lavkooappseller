import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/preview_frame_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class AudioPreview extends StatefulWidget {
  final String url;
  final String fileName;
  const AudioPreview({super.key, required this.url, required this.fileName});

  @override
  State<AudioPreview> createState() => _AudioPreviewState();
}

class _AudioPreviewState extends State<AudioPreview> {
  late AudioPlayer _audioPlayer;
  bool isPlaying = false;
  Duration _duration = const Duration();
  Duration _position = const Duration();


  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _audioPlayer.onDurationChanged.listen((Duration d) {
      setState(() {
        _duration = d;
      });
    });

    _audioPlayer.onPositionChanged.listen((Duration p) {
      setState(() {
        _position = p;
      });
    });
  }


  @override
  void dispose() {
    _stop();
    _audioPlayer.dispose();
    super.dispose();
  }



  void _playPause() {
    if (isPlaying) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play(UrlSource(widget.url));
    }
    setState(() {
      isPlaying = !isPlaying;
    });
  }

  void _stop() {
    _audioPlayer.stop();
    setState(() {
      isPlaying = false;
    });
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }





  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle time = robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText);

    return PreviewFrameWidget(
      title: widget.fileName,
      child: Row(children: [
        IconButton.filled(
          tooltip: getTranslated(isPlaying ? 'pause' : 'play', context),
          onPressed: _playPause,
          icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
        ),
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Slider(
              value: _position.inSeconds.toDouble(),
              min: 0.0,
              max: _duration.inSeconds.toDouble(),
              onChanged: (double value) {
                setState(() {
                  _audioPlayer.seek(Duration(seconds: value.toInt()));
                });
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_formatDuration(_position), style: time),
                Text(_formatDuration(_duration), style: time),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
