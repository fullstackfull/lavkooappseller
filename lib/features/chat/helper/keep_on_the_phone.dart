import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Loads what was sent in a conversation onto the phone, once the phone may say how far it is.
Future<void> keepOnThePhone(BuildContext context, List<Attachment> sent) async {
  final List<Attachment> files = <Attachment>[
    for (final Attachment file in sent)
      if (file.path?.isNotEmpty ?? false) file
  ];
  if (files.isEmpty) return;

  final ChatController chats = context.read<ChatController>();
  final PermissionStatus may = await Permission.notification.request();
  if (!may.isGranted) {
    if (may.isDenied || may.isPermanentlyDenied) await openAppSettings();
    return;
  }

  final Directory? directory = await _downloads();
  if (directory == null || !context.mounted) return;
  showCustomSnackBarWidget(
      files.length == 1
          ? getTranslated('downloading_files', context)
          : '${getTranslated('downloading_files', context)}: ${files.length}',
      context,
      isError: false);

  for (final Attachment file in files) {
    final String name = nameOfAFile(file.key ?? file.path);
    chats.downloadFile(
        file.path!, directory.path, '${directory.path}/$name', name);
  }
}

/// The last part of an address, which is what the file is called.
String nameOfAFile(String? address) =>
    Uri.tryParse(address ?? '')?.pathSegments.lastOrNull ?? '';

Future<Directory?> _downloads() async {
  final Directory shared = Directory('/storage/emulated/0/Download');
  if (await shared.exists()) return shared;

  return Platform.isAndroid
      ? getExternalStorageDirectory()
      : getApplicationSupportDirectory();
}
