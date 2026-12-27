import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/edt_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';

class _Products implements AddProductServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  final List<Language> languages = <Language>[
    Language(code: 'en', name: 'english'),
    Language(code: 'sa', name: 'Arabic')
  ];

  List<String> openedWith(EditProductModel product) {
    final AddProductController form =
        AddProductController(shopServiceInterface: _Products());
    form.getTitleAndDescriptionList(languages, product);

    return <String>[
      for (final TextEditingController box in <TextEditingController>[
        ...form.titleControllerList,
        ...form.descriptionControllerList
      ])
        box.text
    ];
  }

  Translations written(String locale, String key, String value) =>
      Translations(locale: locale, key: key, value: value);

  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'a product whose first language is the shop\'s own opens with both its languages',
      () {
    expect(
      openedWith(EditProductModel(
          name: 'Rose balm',
          details: '<p>A balm</p>',
          translations: <Translations>[
            written('sa', 'name', 'بلسم'),
            written('sa', 'description', '<p>وصف</p>')
          ])),
      <String>['Rose balm', 'بلسم', 'A balm', 'وصف'],
    );
  });

  test(
      'a product of a shop whose own language is the second one keeps the words of the first',
      () {
    expect(
      openedWith(EditProductModel(
          name: 'بلسم',
          details: '<p>وصف</p>',
          translations: <Translations>[
            written('en', 'name', 'Rose balm'),
            written('en', 'description', '<p>A balm</p>')
          ])),
      <String>['Rose balm', 'بلسم', 'A balm', 'وصف'],
    );
  });
}
