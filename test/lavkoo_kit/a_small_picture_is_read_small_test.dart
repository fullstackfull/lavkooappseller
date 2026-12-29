import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';

const String _address = 'http://localhost/a.png';

Future<int?> _readAt(WidgetTester tester, Widget picture) async {
  await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(devicePixelRatio: 3),
      child: Directionality(
          textDirection: TextDirection.rtl, child: Center(child: picture))));

  return tester
      .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
      .memCacheWidth;
}

void main() {
  testWidgets(
      'a small picture is read at twice its room, not at the size of its file',
      (WidgetTester tester) async {
    expect(
        await _readAt(tester,
            const CustomImageWidget(image: _address, width: 40, height: 60)),
        360);
    expect(
        await _readAt(tester,
            const LavkooFaceWidget(name: 'Huda', address: _address, size: 50)),
        300);
  });

  testWidgets(
      'one with no size of its own, or that grows on the next page, is read whole',
      (WidgetTester tester) async {
    expect(await _readAt(tester, const CustomImageWidget(image: _address)),
        isNull);
    expect(
        await _readAt(
            tester,
            const CustomImageWidget(
                image: _address, width: double.infinity, height: 60)),
        isNull);
    expect(
        await _readAt(
            tester,
            const LavkooPhotoWidget(
                url: _address, width: 60, height: 60, travels: 'product 1')),
        isNull);
  });
}
