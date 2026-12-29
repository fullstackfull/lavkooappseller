import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

typedef _Named = ({ProductColors? colour, Map<String?, String> options});

/// One way in which a product can be taken: a shade, a size, a kind of file or two of them together, with what that costs
/// and how many there are. A product that comes in one kind only has a single choice without a name.
@immutable
class ProductChoice {
  const ProductChoice({
    required this.type,
    required this.words,
    required this.price,
    required this.stock,
    this.colour,
    this.picture,
    this.options = const <String?, String>{},
    this.variation,
    this.file,
  });

  /// How the server calls it: 'Rose-50ml'.
  final String type;

  /// What a person calls it, its shade before its size.
  final List<String> words;
  final double price;
  final int stock;

  final ProductColors? colour;

  /// The photograph of its shade, where the shop has one.
  final String? picture;

  /// What was taken of each set of choices, by the name of the set.
  final Map<String?, String> options;
  final Variation? variation;
  final DigitalVariation? file;

  static List<ProductChoice> of(Product product) =>
      product.productType == 'digital' ? _files(product) : _kinds(product);

  static List<ProductChoice> _kinds(Product product) {
    final List<ProductColors> colours =
        product.colors ?? const <ProductColors>[];
    List<_Named> named = <_Named>[
      if (colours.isEmpty) (colour: null, options: const <String?, String>{}),
      for (final ProductColors colour in colours)
        (colour: colour, options: const <String?, String>{}),
    ];
    for (final ChoiceOptions set
        in product.choiceOptions ?? const <ChoiceOptions>[]) {
      named = <_Named>[
        for (final _Named one in named)
          for (final String option in set.options ?? const <String>[])
            (
              colour: one.colour,
              options: <String?, String>{...one.options, set.name: option}
            ),
      ];
    }

    final List<ProductChoice> all = <ProductChoice>[
      for (final _Named one in named) _kind(product, one),
    ];
    final List<ProductChoice> sold = <ProductChoice>[
      for (final ProductChoice choice in all)
        if (choice.variation != null) choice,
    ];

    return sold.isEmpty ? all : sold;
  }

  static ProductChoice _kind(Product product, _Named named) {
    final List<String> words = <String>[
      if (named.colour?.name != null) named.colour!.name!,
      for (final String option in named.options.values) option.trim(),
    ];
    final String type = words.join('-').replaceAll(' ', '');
    final Variation? variation = _firstOf(product.variation,
        (Variation one) => type.isNotEmpty && one.type == type);

    return ProductChoice(
      type: type,
      words: words,
      price: variation?.price ?? product.unitPrice ?? 0,
      stock: variation?.qty ?? product.currentStock ?? 0,
      colour: named.colour,
      picture: _pictureOf(product, named.colour),
      options: named.options,
      variation: variation,
    );
  }

  static String? _pictureOf(Product product, ProductColors? colour) => _firstOf(
      product.colorImagesFullUrl,
      (ColorImagesFullUrl one) =>
          colour != null && '#${one.color}' == colour.code)?.imageName?.path;

  static List<ProductChoice> _files(Product product) {
    final List<ProductChoice> files = <ProductChoice>[
      for (final MapEntry<String, dynamic> kind
          in (product.digitalProductExtensions ?? const <String, dynamic>{})
              .entries)
        for (final Object? extension in kind.value as List<dynamic>)
          _file(product, kind.key, '$extension'),
    ];

    return files.isEmpty
        ? <ProductChoice>[
            ProductChoice(
                type: '',
                words: const <String>[],
                price: product.unitPrice ?? 0,
                stock: product.currentStock ?? 0),
          ]
        : files;
  }

  static ProductChoice _file(Product product, String kind, String extension) {
    final String type = '$kind-$extension';
    final DigitalVariation? file = _firstOf(product.digitalVariation,
        (DigitalVariation one) => one.variantKey == type);

    return ProductChoice(
      type: type,
      words: <String>[kind, extension.trim()],
      price: file?.price ?? product.unitPrice ?? 0,
      stock: product.currentStock ?? 0,
      file: file ?? DigitalVariation(variantKey: type),
    );
  }

  static T? _firstOf<T>(List<T>? all, bool Function(T one) isIt) {
    for (final T one in all ?? <T>[]) {
      if (isIt(one)) return one;
    }
    return null;
  }
}
