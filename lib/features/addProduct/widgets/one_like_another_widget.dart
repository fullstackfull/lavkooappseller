import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Lets a new product begin with everything a product of the shop has: its pictures, its kinds, its words.
class OneLikeAnotherWidget extends StatelessWidget {
  const OneLikeAnotherWidget({super.key});

  Future<void> _choose(BuildContext context) async {
    final NavigatorState pages = Navigator.of(context);
    final Product? chosen = await pages.push<Product>(
        MaterialPageRoute<Product>(
            builder: (_) => ProductListMenuScreen(onChosen: pages.pop)));
    if (chosen == null) return;

    pages.pushReplacement(MaterialPageRoute<void>(
        builder: (_) => AddProductTabView.oneLike(chosen)));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 12, 13),
      onTap: () => _choose(context),
      child: Row(children: <Widget>[
        Icon(Icons.copy_rounded, size: 24, color: palette.accent),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated('begin_with_one_of_yours', context)!,
                  style: LavkooType.label.copyWith(color: palette.text)),
              Text(getTranslated('begin_with_one_of_yours_note', context)!,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: palette.mutedText),
      ]),
    );
  }
}
