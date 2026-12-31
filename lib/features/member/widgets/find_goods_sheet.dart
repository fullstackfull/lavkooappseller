import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Products that are on sale, looked for by a word. It stays open, so that several can be put into the list.
class FindGoodsSheet extends StatefulWidget {
  const FindGoodsSheet(
      {super.key,
      required this.isTaken,
      required this.isFull,
      required this.onAdd});

  final bool Function(OwnProduct product) isTaken;
  final bool Function() isFull;
  final ValueChanged<OwnProduct> onAdd;

  @override
  State<FindGoodsSheet> createState() => _FindGoodsSheetState();
}

class _FindGoodsSheetState extends State<FindGoodsSheet> {
  static const Duration _afterTheLastLetter = Duration(milliseconds: 400);

  final TextEditingController _word = TextEditingController();
  Timer? _soon;
  List<OwnProduct>? _found;
  bool _isRefused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _find());
  }

  @override
  void dispose() {
    _soon?.cancel();
    _word.dispose();
    super.dispose();
  }

  void _findSoon() {
    _soon?.cancel();
    _soon = Timer(_afterTheLastLetter, _find);
  }

  Future<void> _find() async {
    _soon?.cancel();
    if (!mounted) return;
    final String word = _word.text.trim();
    setState(() => _isRefused = false);
    final List<OwnProduct>? found =
        await context.read<MemberController>().find(word);
    // The answer to a word that was typed over is not shown.
    if (!mounted || word != _word.text.trim()) return;
    setState(() {
      _found = found;
      _isRefused = found == null;
    });
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('member_add_a_product', context)!,
        padding: const EdgeInsets.only(bottom: 20),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(getTranslated('done', context)!),
          ),
        ],
        child: Column(children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: CustomSearchFieldWidget(
              controller: _word,
              hint: getTranslated('member_find_hint', context),
              prefix: '',
              iconPressed: _find,
              onSubmit: (_) => _find(),
              onChanged: (_) => _findSoon(),
            ),
          ),
          ..._answer(),
        ]),
      );

  List<Widget> _answer() {
    final List<OwnProduct>? found = _found;
    if (found == null) {
      return <Widget>[
        LavkooUnreadWidget.line(
          why: _isRefused ? 'something_went_wrong' : null,
          again: _find,
          waiting: const LavkooBonesWidget(of: LavkooBones.row, count: 4),
        ),
      ];
    }
    if (found.isEmpty) {
      return <Widget>[
        LavkooEmptyWidget(
            scene: LavkooScene.searchNone,
            sceneSize: 112,
            title: getTranslated('member_nothing_found', context)!),
      ];
    }

    return <Widget>[for (final OwnProduct product in found) _product(product)];
  }

  Widget _product(OwnProduct product) {
    final bool isTaken = widget.isTaken(product);

    return LavkooProductRowWidget(
      url: product.picture,
      name: product.name,
      trailing: isTaken
          ? Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(Icons.check_rounded,
                  size: 22,
                  semanticLabel:
                      getTranslated('member_is_in_the_list', context),
                  color: LavkooPalette.of(context).success),
            )
          : LavkooIconButtonWidget(
              icon: Icons.add_rounded,
              label: getTranslated('add', context)!,
              onTap: widget.isFull()
                  ? null
                  : () => setState(() => widget.onAdd(product)),
            ),
    );
  }
}
