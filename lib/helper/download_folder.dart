import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// The folder a file the seller asked for is kept in: the downloads of an Android phone, and the app's own documents where a phone has none to
/// write into.
Future<Directory> downloadFolder() async {
  final Directory downloads = Directory('/storage/emulated/0/Download');

  return Platform.isAndroid && await downloads.exists()
      ? downloads
      : await getApplicationDocumentsDirectory();
}
