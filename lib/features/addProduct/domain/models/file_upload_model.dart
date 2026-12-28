import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// One kind of a digital product: its price, its code and the file a customer gets for it.
class FileUploadModel {
  FileUploadModel({
    this.priceController,
    this.skuController,
    this.file,
    this.fileName,
    this.keyAtTheServer,
  });

  TextEditingController? priceController;
  TextEditingController? skuController;

  /// Chosen in this form and not yet sent.
  XFile? file;
  String? fileName;

  /// What the server knows it by, once it has it.
  final String? keyAtTheServer;
}
