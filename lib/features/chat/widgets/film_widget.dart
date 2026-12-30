import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/helper/only_https.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:video_player/video_player.dart';

/// A film that plays as long as its page is open and is silent as soon as it is left.
class FilmWidget extends StatefulWidget {
  const FilmWidget(
      {super.key, required this.address, required this.isFromTheServer});

  final String address;
  final bool isFromTheServer;

  @override
  State<FilmWidget> createState() => _FilmWidgetState();
}

class _FilmWidgetState extends State<FilmWidget> {
  late final VideoPlayerController _film = widget.isFromTheServer
      ? VideoPlayerController.networkUrl(Uri.parse(onlyHttps(widget.address)))
      : VideoPlayerController.file(File(widget.address));
  ChewieController? _screen;
  bool _isUnreadable = false;

  @override
  void initState() {
    super.initState();
    _begin();
  }

  Future<void> _begin() async {
    try {
      await _film.initialize();
    } on Exception {
      if (mounted) setState(() => _isUnreadable = true);
      return;
    }
    if (!mounted) return;
    setState(() => _screen = ChewieController(
          videoPlayerController: _film,
          autoPlay: true,
          looping: true,
          allowFullScreen: false,
          aspectRatio: _film.value.aspectRatio,
        ));
  }

  @override
  void dispose() {
    _screen?.dispose();
    _film.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isUnreadable) {
      return LavkooEmptyWidget(
          scene: LavkooScene.candleOut,
          title: getTranslated('film_cannot_be_played', context)!);
    }
    final ChewieController? screen = _screen;

    return Center(
        child: screen == null
            ? const LavkooRingsWidget()
            : Chewie(controller: screen));
  }
}
