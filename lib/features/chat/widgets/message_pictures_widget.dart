import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/features/chat/helper/keep_on_the_phone.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/media_viewer_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The photographs and films of one message laid together as one print: the first large, up to three more
/// beneath it, and how many there are beyond them.
class MessagePicturesWidget extends StatefulWidget {
  const MessagePicturesWidget(
      {super.key, required this.pictures, required this.isMine});

  final List<Attachment> pictures;
  final bool isMine;

  @override
  State<MessagePicturesWidget> createState() => _MessagePicturesWidgetState();
}

class _MessagePicturesWidgetState extends State<MessagePicturesWidget> {
  static const double _gap = 3;
  static const int _beneath = 3;

  /// The first picture of each film, by the address of the film.
  final Map<String, String?> _stills = <String, String?>{};

  @override
  void initState() {
    super.initState();
    _readStills();
  }

  @override
  void didUpdateWidget(MessagePicturesWidget old) {
    super.didUpdateWidget(old);
    if (old.pictures != widget.pictures) _readStills();
  }

  Future<void> _readStills() async {
    final ChatController chats = context.read<ChatController>();
    for (final Attachment sent in widget.pictures) {
      final String address = sent.path ?? '';
      if (!chats.isVideoExtension(address) || _stills.containsKey(address)) {
        continue;
      }
      _stills[address] = null;
      final String? still = await chats.generateThumbnail(address);
      if (!mounted) return;
      setState(() => _stills[address] = still);
    }
  }

  void _open(int at) => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) =>
          MediaViewerScreen(clickedIndex: at, serverMedia: widget.pictures)));

  @override
  Widget build(BuildContext context) {
    final double wide = math.min(MediaQuery.sizeOf(context).width * .64, 300);
    final Widget keep = LavkooRoundButtonWidget(
      icon: Icons.file_download_outlined,
      label: getTranslated('download', context)!,
      size: 44,
      onTap: () => keepOnThePhone(context, widget.pictures),
    );

    return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: <Widget>[
          if (widget.isMine) keep,
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(width: wide, child: _print(wide)),
            ),
          ),
          if (!widget.isMine) keep,
        ]);
  }

  Widget _print(double wide) {
    final int count = widget.pictures.length;
    if (count == 1) {
      return AspectRatio(aspectRatio: 1.15, child: _picture(0));
    }
    if (count == 2) {
      return AspectRatio(
        aspectRatio: 1.5,
        child: Row(spacing: _gap, children: <Widget>[
          Expanded(child: _picture(0)),
          Expanded(child: _picture(1)),
        ]),
      );
    }
    final int shown = math.min(count - 1, _beneath);

    return Column(spacing: _gap, children: <Widget>[
      AspectRatio(aspectRatio: 1.5, child: _picture(0)),
      SizedBox(
        height: wide / math.max(shown, 2.6),
        child: Row(spacing: _gap, children: <Widget>[
          for (int at = 1; at <= shown; at++)
            Expanded(
              child: _picture(at, more: at == shown ? count - 1 - shown : 0),
            ),
        ]),
      ),
    ]);
  }

  Widget _picture(int at, {int more = 0}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String address = widget.pictures[at].path ?? '';
    final bool isFilm =
        context.read<ChatController>().isVideoExtension(address);
    final String? still = _stills[address];

    return LavkooPressWidget(
      onTap: () => _open(at),
      label: '${getTranslated('view', context)} ${at + 1}',
      child: ColoredBox(
        color: palette.surfaceAlt,
        child: Stack(fit: StackFit.expand, children: <Widget>[
          if (!isFilm)
            CustomImageWidget(image: address, fit: BoxFit.cover)
          else if (still?.isNotEmpty ?? false)
            Image.file(File(still!), fit: BoxFit.cover),
          if (isFilm && more == 0) const Center(child: _PlayMark()),
          if (more > 0)
            ColoredBox(
              color: const Color(0xB30A2A1E),
              child: Center(
                child: Text('+$more',
                    textDirection: TextDirection.ltr,
                    style: LavkooType.figure(26,
                        weight: 400, color: Colors.white)),
              ),
            ),
        ]),
      ),
    );
  }
}

class _PlayMark extends StatelessWidget {
  const _PlayMark();

  @override
  Widget build(BuildContext context) {
    const LavkooPalette palette = LavkooPalette.dark;

    return Container(
      width: 48,
      height: 48,
      decoration:
          BoxDecoration(color: palette.accentBright, shape: BoxShape.circle),
      child: const Icon(Icons.play_arrow_rounded,
          size: 28, color: Color(0xFF0A2A1E)),
    );
  }
}
