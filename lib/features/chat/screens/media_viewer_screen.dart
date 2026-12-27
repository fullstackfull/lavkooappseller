import 'dart:io';
import 'dart:isolate';
import 'dart:ui';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:video_player/video_player.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class MediaViewerScreen extends StatefulWidget {
  final int clickedIndex;
  final List<Attachment>? serverMedia;
  final List<XFile>? localMedia;
  const MediaViewerScreen({super.key, this.serverMedia, this.localMedia,required this.clickedIndex});

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  VideoPlayerController? controller;
  ChewieController? chewController;
  late PageController pageController ;
  int currentIndex = 0;
  late bool _fromNetwork;
  final ReceivePort _port = ReceivePort();


  @override
  void initState() {

    _fromNetwork = widget.serverMedia?.isNotEmpty ?? false;
    currentIndex = widget.clickedIndex;

    pageController = PageController(initialPage: widget.clickedIndex);

    _loadVideo();

    IsolateNameServer.registerPortWithName(_port.sendPort, 'downloader_send_port');
    _port.listen((dynamic data) {
      setState((){ });
    });

    FlutterDownloader.registerCallback(downloadCallback);


    super.initState();
  }

  @pragma('vm:entry-point')
  static void downloadCallback(String id, int status, int progress) {
    final SendPort? send = IsolateNameServer.lookupPortByName('downloader_send_port');
    send?.send([id, status, progress]);
  }


  Future _loadVideo() async {
    final ChatController chatController = Provider.of<ChatController>(context, listen: false);


    if(_fromNetwork && (widget.serverMedia?.isNotEmpty ?? false)){
      if(chatController.isVideoExtension(widget.serverMedia?[currentIndex].path ?? '')){
        controller =  VideoPlayerController.networkUrl(Uri.parse('${widget.serverMedia![currentIndex].path}'));


      }
    }else{
      if(chatController.isVideoExtension(widget.localMedia?[currentIndex].path ?? '')){
        controller = VideoPlayerController.file(File(widget.localMedia![currentIndex].path));

      }
    }

    if(controller != null){
      chewController = ChewieController(
        videoPlayerController: controller!,
        autoPlay: true,
        looping: true,
        allowFullScreen: false,
        placeholder: const Center(child: CircularProgressIndicator()),
      );

      chewController?.play();

      bool isNotExecute = true;

      chewController?.videoPlayerController.addListener(() {
        if((controller?.value.isInitialized ?? false) && isNotExecute){
          isNotExecute = false;
          setState(() {
            chewController = ChewieController(
              videoPlayerController: controller!,
              autoPlay: true,
              looping: true,
              allowFullScreen: false,
              aspectRatio: controller?.value.aspectRatio,
              placeholder: const Center(child: CircularProgressIndicator()),
            );


          });
        }
      });
    }


  }

  @override
  void dispose() {
    chewController?.dispose();
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ChatController chatController = Provider.of<ChatController>(context, listen: false);
    final bool isLtr = Provider.of<LocalizationController>(context, listen: false).isLtr;

    final int count = (_fromNetwork ? widget.serverMedia?.length : widget.localMedia?.length) ?? 0;
    final String? path = _fromNetwork ? widget.serverMedia![currentIndex].path : widget.localMedia![currentIndex].path;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: ()=> Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
        titleSpacing: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_extractFileName(path), maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
              style: robotoMedium.copyWith(fontSize: 14.5, color: Colors.white)),
          if (count > 1)
            Text('${currentIndex + 1} / $count', textDirection: TextDirection.ltr,
                style: robotoRegular.copyWith(fontSize: 12.5, color: Colors.white70)),
        ]),
        actions: [
          IconButton(
            tooltip: getTranslated('download', context),
            onPressed: ()=> _download(path),
            icon: const Icon(Icons.file_download_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(children: [
          PageView.builder(
            controller: pageController,
            itemCount: count,
            onPageChanged: (index) async{
              currentIndex = index;

              await _loadVideo();
              setState(() {});
            },
            itemBuilder: (context, index) {
              if (chatController.isVideoExtension(path ?? '') && chewController != null) {
                return Center(child: Chewie(controller: chewController!));
              }
              return InteractiveViewer(
                child: Center(
                  child: _fromNetwork
                      ? CustomImageWidget(fit: BoxFit.contain, image: path ?? '')
                      : Image.file(File(path!), fit: BoxFit.contain),
                ),
              );
            },
          ),

          if(_isButtonAvailable() )...[
            Align(
              alignment: Alignment.centerLeft,
              child: _step(context, Icons.chevron_left_rounded, isLtr ? 'previous' : 'next',
                  isLast: currentIndex == (isLtr ? 0 : _getLastIndex()), onTap: () => _leftButtonOnPress(isLtr)),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: _step(context, Icons.chevron_right_rounded, isLtr ? 'next' : 'previous',
                  isLast: currentIndex == (isLtr ? _getLastIndex() : 0), onTap: () => _rightButtonOnPress(isLtr)),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _step(BuildContext context, IconData icon, String label, {required bool isLast, required VoidCallback onTap}) => Padding(
        padding: const EdgeInsets.all(8),
        child: IconButton(
          tooltip: getTranslated(label, context),
          onPressed: isLast ? null : onTap,
          style: IconButton.styleFrom(
            minimumSize: const Size.square(LavkooShape.touch),
            backgroundColor: Colors.black54,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white38,
          ),
          icon: Icon(icon, size: 28),
        ),
      );

  void _rightButtonOnPress(bool isLtr) {
    if(isLtr) {
      if (currentIndex < _getLastIndex()) {
        pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      }
    }else {
      if (currentIndex > 0) {
        pageController.previousPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut);
      }
    }
  }

  void _leftButtonOnPress(bool isLtr) {
    if(!isLtr) {
      if (currentIndex < _getLastIndex()) {
        pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      }
    }else {
      if (currentIndex > 0) {
        pageController.previousPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut);
      }
    }
  }



  bool _isButtonAvailable() => _fromNetwork ? (widget.serverMedia?.length ?? 0) > 1 : (widget.localMedia?.length ?? 0) > 1 ;

  int _getLastIndex() => ((_fromNetwork ? widget.serverMedia?.length : widget.localMedia?.length) ?? 0) - 1;

  Future<void> _download(String? url) async {
    if(url == null) return;
    final ChatController chatController = Provider.of<ChatController>(context, listen: false);

    final status = await Permission.notification.request();

    if(status.isGranted){
      Directory? directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()){
        directory = Platform.isAndroid
            ? await getExternalStorageDirectory() //FOR ANDROID
            : await getApplicationSupportDirectory();
      }

      chatController.downloadFile(url, directory!.path, "${directory.path}/$url", url);


    }else if(status.isDenied || status.isPermanentlyDenied){
      await openAppSettings();
    }
  }

  String _extractFileName(String? url) {
    return Uri.parse(url ?? '').pathSegments.last;
  }

}
