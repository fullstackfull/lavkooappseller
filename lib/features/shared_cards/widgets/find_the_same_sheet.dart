import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/controllers/shared_card_controller.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/domain/models/shared_offer.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// First the product of the shop, then the same one at another seller, and the two are sent to be looked at. It answers with true once sent.
class FindTheSameSheet extends StatefulWidget {
  const FindTheSameSheet({super.key});

  @override
  State<FindTheSameSheet> createState() => _FindTheSameSheetState();
}

class _FindTheSameSheetState extends State<FindTheSameSheet> {
  static const Duration _afterTheLastLetter = Duration(milliseconds: 400);

  final TextEditingController _words = TextEditingController();
  Timer? _soon;
  SharedProduct? _own;
  SharedProduct? _other;
  List<SharedProduct>? _found;
  bool _isUnread = false;
  String? _whyNot;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _find());
  }

  @override
  void dispose() {
    _soon?.cancel();
    _words.dispose();
    super.dispose();
  }

  void _findSoon() {
    _soon?.cancel();
    _soon = Timer(_afterTheLastLetter, _find);
  }

  Future<void> _find() async {
    _soon?.cancel();
    if (!mounted) return;
    final String words = _words.text.trim();
    final SharedProduct? own = _own;
    setState(() => _isUnread = false);
    final List<SharedProduct>? found = await context
        .read<SharedCardController>()
        .find(words, forProduct: own?.id);
    // The answer to words that were typed over, or to the step before, is not shown.
    if (!mounted || words != _words.text.trim() || own != _own) return;
    setState(() {
      _found = found;
      _isUnread = found == null;
    });
  }

  void _begin(SharedProduct? own) {
    _words.clear();
    setState(() {
      _own = own;
      _other = null;
      _found = null;
      _whyNot = null;
    });
    _find();
  }

  Future<void> _send() async {
    final String? whyNot =
        await context.read<SharedCardController>().ask(_own!.id, _other!.id);
    if (!mounted) return;
    if (whyNot != null) {
      setState(() => _whyNot = whyNot);
      return;
    }
    LavkooHaptics.success();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final SharedProduct? own = _own;

    return LavkooSheetWidget(
      title: getTranslated(
          own == null ? 'your_product' : 'who_sells_the_same', context)!,
      padding: const EdgeInsets.only(bottom: 20),
      above: _whyNot == null
          ? null
          : Text(_whyNot!,
              style: LavkooType.small
                  .copyWith(color: LavkooPalette.of(context).error)),
      actions: <Widget>[
        if (own != null) ...<Widget>[
          OutlinedButton(
              onPressed: () => _begin(null),
              child: Text(getTranslated('back', context)!)),
          LavkooBusyButtonWidget(
            text: getTranslated('it_is_the_same', context)!,
            isBusy: context.watch<SharedCardController>().isSending,
            onPressed: _other == null ? null : _send,
          ),
        ],
      ],
      child: Column(children: <Widget>[
        if (own != null) _row(own, isChosen: true, onTap: null),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: CustomSearchFieldWidget(
            controller: _words,
            hint: getTranslated('name_or_barcode', context),
            prefix: '',
            iconPressed: _find,
            onSubmit: (_) => _find(),
            onChanged: (_) => _findSoon(),
          ),
        ),
        ..._answer(),
      ]),
    );
  }

  List<Widget> _answer() {
    final List<SharedProduct>? found = _found;
    if (found == null) {
      return <Widget>[
        LavkooUnreadWidget.line(
          why: _isUnread ? 'something_went_wrong' : null,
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
            title: getTranslated('nothing_found_by_these_words', context)!,
            note: getTranslated('search_by_another_word_of_the_name', context)),
      ];
    }

    return <Widget>[
      for (final SharedProduct one in found)
        _row(one,
            isChosen: one.id == _other?.id,
            onTap: () => _own == null
                ? _begin(one)
                : setState(() {
                    _other = one;
                    _whyNot = null;
                  })),
    ];
  }

  Widget _row(SharedProduct product,
          {required bool isChosen, required VoidCallback? onTap}) =>
      Semantics(
        selected: isChosen,
        child: LavkooProductRowWidget(
          url: product.photo,
          name: product.name,
          brand: product.brand,
          note: product.barcode.isEmpty ? null : product.barcode,
          onTap: onTap,
          trailing: isChosen
              ? Icon(Icons.check_circle_rounded,
                  size: 24, color: LavkooPalette.of(context).success)
              : null,
        ),
      );
}
