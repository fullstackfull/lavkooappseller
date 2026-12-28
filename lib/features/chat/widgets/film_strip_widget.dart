import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// All pictures of the dark room beside each other. The one on the screen is lit; a touch goes to any
/// other, the buttons at its ends go one further.
class FilmStripWidget extends StatefulWidget {
  const FilmStripWidget({
    super.key,
    required this.addresses,
    required this.isFromTheServer,
    required this.shown,
    required this.onChosen,
  });

  final List<String> addresses;
  final bool isFromTheServer;
  final int shown;
  final ValueChanged<int> onChosen;

  @override
  State<FilmStripWidget> createState() => _FilmStripWidgetState();
}

class _FilmStripWidgetState extends State<FilmStripWidget> {
  static const double _picture = 58;
  static const double _gap = 8;

  final ScrollController _strip = ScrollController();

  @override
  void didUpdateWidget(FilmStripWidget old) {
    super.didUpdateWidget(old);
    if (old.shown != widget.shown) _bringIntoTheLight();
  }

  @override
  void dispose() {
    _strip.dispose();
    super.dispose();
  }

  void _bringIntoTheLight() {
    final ScrollPosition strip = _strip.position;
    final double wanted = widget.shown * (_picture + _gap) -
        strip.viewportDimension / 2 +
        _picture / 2;
    final double to = wanted.clamp(0, strip.maxScrollExtent);
    if (LavkooMotion.isReducedByDevice(context)) {
      _strip.jumpTo(to);
    } else {
      _strip.animateTo(to,
          duration: LavkooMotion.lightOut, curve: LavkooMotion.curve);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        child: Row(spacing: 10, children: <Widget>[
          _step(Icons.arrow_back_ios, 'previous', widget.shown - 1),
          Expanded(
            child: SingleChildScrollView(
              controller: _strip,
              scrollDirection: Axis.horizontal,
              child: Row(spacing: _gap, children: <Widget>[
                for (final (int at, String address) in widget.addresses.indexed)
                  _still(at, address),
              ]),
            ),
          ),
          _step(Icons.arrow_forward_ios, 'next', widget.shown + 1),
        ]),
      );

  Widget _step(IconData icon, String word, int to) => LavkooRoundButtonWidget(
        icon: icon,
        label: getTranslated(word, context)!,
        size: 44,
        onTap: to < 0 || to >= widget.addresses.length
            ? null
            : () => widget.onChosen(to),
      );

  Widget _still(int at, String address) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isShown = at == widget.shown;
    final bool isFilm =
        context.read<ChatController>().isVideoExtension(address);

    return LavkooPressWidget(
      label: '${at + 1}',
      onTap: () => widget.onChosen(at),
      child: AnimatedOpacity(
        opacity: isShown ? 1 : .5,
        duration: LavkooMotion.lightOut,
        child: Container(
          width: _picture,
          height: _picture,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(LavkooShape.photo)),
          foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LavkooShape.photo),
              border: Border.all(
                  color: isShown ? palette.accent : palette.border,
                  width: isShown ? 2 : 1)),
          child: isFilm
              ? Icon(Icons.play_arrow_rounded, color: palette.accent)
              : widget.isFromTheServer
                  ? CustomImageWidget(image: address, fit: BoxFit.cover)
                  : Image.file(File(address), fit: BoxFit.cover),
        ),
      ),
    );
  }
}
