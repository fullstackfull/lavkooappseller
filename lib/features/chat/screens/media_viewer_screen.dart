import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/features/chat/helper/keep_on_the_phone.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/film_strip_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/film_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

/// The dark room of a conversation: one photograph or film large, all of them on a strip beneath it.
class MediaViewerScreen extends StatefulWidget {
  final int clickedIndex;
  final List<Attachment>? serverMedia;
  final List<XFile>? localMedia;
  const MediaViewerScreen(
      {super.key,
      this.serverMedia,
      this.localMedia,
      required this.clickedIndex});

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  static const String _portName = 'downloader_send_port';

  late final PageController pageController =
      PageController(initialPage: widget.clickedIndex);
  final ReceivePort _port = ReceivePort();
  late int currentIndex = widget.clickedIndex;

  bool get _isFromTheServer => widget.serverMedia?.isNotEmpty ?? false;

  late final List<String> _addresses = _isFromTheServer
      ? <String>[
          for (final Attachment sent in widget.serverMedia!) sent.path ?? ''
        ]
      : <String>[
          for (final XFile held in widget.localMedia ?? <XFile>[]) held.path
        ];

  @override
  void initState() {
    super.initState();
    IsolateNameServer.registerPortWithName(_port.sendPort, _portName);
    FlutterDownloader.registerCallback(downloadCallback);
  }

  @pragma('vm:entry-point')
  static void downloadCallback(String id, int status, int progress) =>
      IsolateNameServer.lookupPortByName(_portName)
          ?.send(<Object>[id, status, progress]);

  @override
  void dispose() {
    IsolateNameServer.removePortNameMapping(_portName);
    _port.close();
    pageController.dispose();
    super.dispose();
  }

  void _goTo(int at) {
    if (LavkooMotion.isReducedByDevice(context)) {
      pageController.jumpToPage(at);
    } else {
      pageController.animateToPage(at,
          duration: LavkooMotion.lightOut, curve: LavkooMotion.curve);
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
        data:
            lavkooTheme(Brightness.dark, languageCode: LavkooType.languageCode),
        child: Builder(
          builder: (BuildContext context) => Scaffold(
            body: SafeArea(
              child: Column(children: <Widget>[
                _head(context),
                Expanded(child: _pages()),
                if (_addresses.length > 1)
                  FilmStripWidget(
                    addresses: _addresses,
                    isFromTheServer: _isFromTheServer,
                    shown: currentIndex,
                    onChosen: _goTo,
                  ),
              ]),
            ),
          ),
        ),
      );

  Widget _head(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(spacing: 12, children: <Widget>[
        LavkooRoundButtonWidget(
          icon: Icons.close_rounded,
          label: MaterialLocalizations.of(context).closeButtonTooltip,
          onTap: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: Column(children: <Widget>[
            Text('${currentIndex + 1} / ${_addresses.length}',
                textDirection: TextDirection.ltr,
                style: LavkooType.figure(17, weight: 450, color: palette.text)),
            Text(nameOfAFile(_addresses[currentIndex]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: LavkooType.note
                    .copyWith(fontSize: 13, color: palette.mutedText)),
          ]),
        ),
        if (_isFromTheServer)
          LavkooRoundButtonWidget(
            icon: Icons.file_download_outlined,
            label: getTranslated('download', context)!,
            onTap: () => keepOnThePhone(
                context, <Attachment>[widget.serverMedia![currentIndex]]),
          )
        else
          const SizedBox(width: 46),
      ]),
    );
  }

  Widget _pages() {
    final ChatController chats = context.read<ChatController>();

    return PageView.builder(
      controller: pageController,
      itemCount: _addresses.length,
      onPageChanged: (int at) => setState(() => currentIndex = at),
      itemBuilder: (_, int at) {
        final String address = _addresses[at];
        if (chats.isVideoExtension(address)) {
          return FilmWidget(
              address: address, isFromTheServer: _isFromTheServer);
        }

        return InteractiveViewer(
          maxScale: 4,
          child: SizedBox.expand(
            child: _isFromTheServer
                ? CustomImageWidget(image: address, fit: BoxFit.contain)
                : Image.file(File(address), fit: BoxFit.contain),
          ),
        );
      },
    );
  }
}
