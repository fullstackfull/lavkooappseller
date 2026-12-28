import 'package:flutter/material.dart';

class VariantTypeModel {
  String variantType;
  TextEditingController controller;
  TextEditingController qtyController;
  FocusNode node;
  FocusNode? qtyNode;
  String? sku;

  /// Its options as they were written, where [variantType] is the key the server knows it by.
  final List<String> options;

  VariantTypeModel({required this.variantType,required this.controller, required this.node, required this.qtyController, this.qtyNode, this.sku, this.options = const <String>[]});
}
