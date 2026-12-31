import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';

import 'support/a_page_of_the_shop.dart';

/// SEL-15: a photograph of a product was sent as the camera wrote it, and one at a time.
class _NoServer implements AddProductServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const MethodChannel gallery =
      MethodChannel('plugins.flutter.io/image_picker');
  final List<MethodCall> asked = <MethodCall>[];
  late Directory phone;

  String aPicture(String name) =>
      (File('${phone.path}/$name')..writeAsBytesSync(<int>[1, 2, 3])).path;

  setUp(() {
    asked.clear();
    phone = Directory.systemTemp.createTempSync('gallery');
  });
  tearDown(() => phone.deleteSync(recursive: true));

  Future<void> open(WidgetTester tester, List<String> chosen) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(gallery,
        (MethodCall call) async {
      asked.add(call);
      return call.method.startsWith('pickMulti') ? chosen : chosen.first;
    });
    await openInTheShop(tester, (_) => const SizedBox.expand(),
        providers: <SingleChildWidget>[]);
  }

  void expectTheSizeOfAScreen(MethodCall call) {
    expect(call.arguments['maxWidth'], 2000);
    expect(call.arguments['maxHeight'], 2000);
    expect(call.arguments['imageQuality'], 85);
  }

  testWidgets('one is asked for no larger than it is shown',
      (WidgetTester tester) async {
    await open(tester, <String>[aPicture('front.jpg')]);
    final XFile? picked = await tester.runAsync<XFile?>(() =>
        ImageValidationHelper.validateAndPickImage(
            context: Get.context!, source: ImageSource.gallery));

    expect(picked?.name, 'front.jpg');
    expectTheSizeOfAScreen(asked.single);
  });

  testWidgets('several further pictures of a product come at once, in order',
      (WidgetTester tester) async {
    await open(tester, <String>[
      aPicture('side.jpg'),
      aPicture('notes.txt'),
      aPicture('back.webp'),
    ]);
    final AddProductImageController pictures =
        AddProductImageController(shopServiceInterface: _NoServer());
    await tester.runAsync(() => pictures.pickImage(ProductPicture.further));
    await tester.pump();

    expect(pictures.withoutColor.map((picture) => picture.image?.name),
        <String>['side.jpg', 'back.webp']);
    expect(find.textContaining(' 2 (notes.txt)'), findsOneWidget,
        reason: 'what does not fit is named, and keeps nothing else back');
    expectTheSizeOfAScreen(asked.single);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });
}
