import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_next_screen.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_screen.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_seo_screen.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/product_kinds_screen.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/product_pictures_screen.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a chapter is called, where it is written, and what stands in it so far.
extension ProductChapterWords on ProductChapter {
  IconData get icon => switch (this) {
        ProductChapter.basics => Icons.sell_outlined,
        ProductChapter.pictures => Icons.image_outlined,
        ProductChapter.kinds => Icons.palette_outlined,
        ProductChapter.price => Icons.payments_outlined,
        ProductChapter.search => Icons.search_rounded,
      };

  String titleIn(BuildContext context, ProductDraft draft) => getTranslated(
      switch (this) {
        ProductChapter.basics => 'chapter_basics',
        ProductChapter.pictures => 'chapter_pictures',
        ProductChapter.kinds =>
          draft.isPhysical ? 'chapter_kinds' : 'chapter_files',
        ProductChapter.price =>
          draft.isPhysical ? 'chapter_price' : 'chapter_price_alone',
        ProductChapter.search => 'chapter_search',
      },
      context)!;

  Widget page(ProductDraft draft) => switch (this) {
        ProductChapter.basics => AddProductScreen(draft: draft),
        ProductChapter.pictures => ProductPicturesScreen(draft: draft),
        ProductChapter.kinds => ProductKindsScreen(draft: draft),
        ProductChapter.price => AddProductNextScreen(draft: draft),
        ProductChapter.search => AddProductSeoScreen(draft: draft),
      };

  /// Goes from the chapter that is open to this one: the way back leads to the product, not through every chapter.
  void openInstead(BuildContext context, ProductDraft draft) {
    final Widget chapter = page(draft);
    Navigator.pushReplacement(
        context, MaterialPageRoute<void>(builder: (_) => chapter));
  }

  /// What was written in it, or what it asks for while there is nothing.
  String factIn(BuildContext context, ProductDraft draft) {
    String words(String key) => getTranslated(key, context)!;

    return switch (this) {
      ProductChapter.basics => draft.category?.name == null
          ? words('chapter_basics_note')
          : listed(context, <String>[
              draft.category!.name!,
              if (draft.brandName case final String brand) brand,
            ]),
      ProductChapter.pictures => draft.countOfPictures == 0
          ? words('chapter_pictures_note')
          : '${words('pictures_so_far')}: ${draft.countOfPictures}',
      ProductChapter.kinds => draft.hasKinds
          ? '${words('kinds_so_far')}: ${draft.countOfKinds}'
          : draft.isDone(this)
              ? words(
                  draft.isPhysical ? 'comes_in_one_kind' : 'comes_in_one_file')
              : words(draft.isPhysical
                  ? 'chapter_kinds_note'
                  : 'chapter_files_note'),
      ProductChapter.price => draft.price <= 0
          ? words('chapter_price_note')
          : draft.isPhysical
              ? '${words('current_stock')}: ${draft.kinds.totalQuantityController.text}'
              : words('a_file_never_runs_out'),
      ProductChapter.search => draft.seoTitle.text.trim().isEmpty
          ? words('chapter_search_note')
          : draft.seoTitle.text.trim(),
    };
  }
}
