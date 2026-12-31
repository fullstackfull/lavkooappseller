import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/find_goods_sheet.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/language_of_the_words_widget.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/share_own_page.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/what_i_say_to_it_sheet.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One list of products: what it is called, what stands in it and in which order. It is kept whole, as a draft.
class OwnListScreen extends StatefulWidget {
  const OwnListScreen({super.key, this.list});

  /// Nothing for a new one.
  final OwnList? list;

  @override
  State<OwnListScreen> createState() => _OwnListScreenState();
}

class _OwnListScreenState extends State<OwnListScreen> {
  static const List<(String, String, int)> _fields = <(String, String, int)>[
    ('title', 'member_list_title', 120),
    ('intro', 'member_list_intro', 300),
  ];

  late final MemberController _desk = context.read<MemberController>();
  late final OwnGoods _goods = _desk.goods!;
  late final List<OwnLanguage> _languages = _desk.page!.languages;
  late final Map<String, Map<String, TextEditingController>> _said =
      <String, Map<String, TextEditingController>>{
    for (final OwnLanguage language in _languages)
      language.code: <String, TextEditingController>{
        for (final (String field, _, _) in _fields)
          field: TextEditingController(
              text: widget.list?.words[language.code]?[field] ?? '')
            ..addListener(_touch),
      },
  };
  late final List<OwnProduct> _products = <OwnProduct>[
    ...?widget.list?.products
  ];
  late String _kind = widget.list?.kind ?? _goods.kinds.keys.first;
  late bool _isShown = widget.list?.isShown ?? true;
  late OwnLanguage? _language = _languages.firstOrNull;
  bool _isChanged = false;

  bool get _isFull => _products.length >= _goods.mostInAList;

  @override
  void dispose() {
    for (final Map<String, TextEditingController> fields in _said.values) {
      for (final TextEditingController field in fields.values) {
        field.dispose();
      }
    }
    super.dispose();
  }

  void _touch() {
    if (!_isChanged && mounted) setState(() => _isChanged = true);
  }

  void _change(VoidCallback change) => setState(() {
        change();
        _isChanged = true;
      });

  void _move(int from, int by) =>
      _change(() => _products.insert(from + by, _products.removeAt(from)));

  Future<void> _add() => askMember<void>(
        context,
        FindGoodsSheet(
          isTaken: (OwnProduct product) =>
              _products.any((OwnProduct one) => one.id == product.id),
          isFull: () => _isFull,
          onAdd: (OwnProduct product) => _change(() => _products.add(product)),
        ),
      );

  Future<void> _say(int at) async {
    final OwnProduct? said = await askMember<OwnProduct>(
        context,
        WhatISayToItSheet(
            product: _products[at],
            hasSteps: _kind == OwnList.routine,
            besides: _goods.beside));
    if (said != null && mounted) _change(() => _products[at] = said);
  }

  Future<void> _leaveWith(Future<MemberAnswer> Function() act) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final MemberAnswer answer = await act();
    if (!mounted) return;
    tellMember(context, answer);
    if (!answer.isTaken) return;
    setState(() => _isChanged = false);
    Navigator.of(context).pop();
  }

  void _keep() => _leaveWith(() => _desk.saveList(OwnList(
        id: widget.list?.id,
        kind: _kind,
        heading: '',
        isShown: _isShown,
        words: <String, Map<String, String>>{
          for (final MapEntry(key: String language, value: fields)
              in _said.entries)
            language: <String, String>{
              for (final MapEntry(key: String field, value: written)
                  in fields.entries)
                field: written.text.trim(),
            },
        },
        products: _products,
      )));

  void _askToRemove() => LavkooAskWidget.show(
        context,
        title: getTranslated('member_remove_list_ask', context)!,
        note: getTranslated('member_remove_list_note', context)!,
        action: getTranslated('member_remove_list', context)!,
        onYes: () => _leaveWith(() => _desk.removeList(widget.list!.id!)),
      );

  @override
  Widget build(BuildContext context) => AskBeforeLeavingWidget(
        isChanged: _isChanged,
        child: Scaffold(
          appBar: LavkooPageBarWidget(
            name: widget.list?.heading ??
                getTranslated('member_new_list', context)!,
            onBack: () => Navigator.of(context).maybePop(),
            offers: widget.list?.id == null
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: LavkooRoundButtonWidget(
                      icon: Icons.delete_outline_rounded,
                      label: getTranslated('member_remove_list', context)!,
                      onTap: _askToRemove,
                    ),
                  ),
          ),
          bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
            LavkooBusyButtonWidget(
              text: getTranslated('member_keep_as_a_draft', context)!,
              isBusy: context.watch<MemberController>().isBusy,
              onPressed: _isChanged ? _keep : null,
            ),
          ]),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: <Widget>[
              ..._theProducts(),
              LavkooSectionTitleWidget(
                  title: getTranslated('member_about_the_list', context)!,
                  padding: const EdgeInsets.fromLTRB(4, 28, 4, 12)),
              LavkooSelectWidget<String>(
                label: getTranslated('member_list_kind', context)!,
                isNamedAbove: true,
                options: _goods.kinds,
                chosen: _kind,
                onChosen: (String kind) => _change(() => _kind = kind),
              ),
              const SizedBox(height: 18),
              if (_language case final OwnLanguage language) ...<Widget>[
                LanguageOfTheWordsWidget(
                  languages: _languages,
                  chosen: language,
                  onChosen: (OwnLanguage chosen) =>
                      setState(() => _language = chosen),
                ),
                for (final (String field, String word, int most) in _fields)
                  _field(language, field, word, most),
              ],
              LavkooSwitchFieldWidget(
                title: getTranslated('member_list_is_shown', context)!,
                note: getTranslated('member_list_is_shown_note', context),
                value: _isShown,
                onChanged: (bool isShown) => _change(() => _isShown = isShown),
              ),
            ],
          ),
        ),
      );

  List<Widget> _theProducts() => <Widget>[
        LavkooSectionTitleWidget(
          title: getTranslated('products', context)!,
          note: getTranslated('member_order_note', context),
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
        ),
        if (_products.isNotEmpty)
          LavkooCardWidget(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: <Widget>[
              for (int at = 0; at < _products.length; at++) _product(at),
            ]),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isFull ? null : _add,
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(getTranslated('member_add_a_product', context)!),
        ),
        if (_isFull)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
                getTranslated('member_list_is_full', context)!
                    .replaceFirst('{count}', '${_goods.mostInAList}'),
                style: LavkooType.note
                    .copyWith(color: LavkooPalette.of(context).secondText)),
          ),
      ];

  Widget _product(int at) {
    final OwnProduct product = _products[at];

    return LavkooProductRowWidget(
      key: ValueKey<int>(product.id),
      url: product.picture,
      name: product.name,
      note: listed(context, <String?>[
        if (_kind == OwnList.routine) product.step,
        switch (product.beside?.kind) {
          BesideKind.picture => getTranslated('member_with_a_picture', context),
          BesideKind.film ||
          BesideKind.link =>
            getTranslated('member_with_a_film', context),
          null => null,
        },
        product.says,
      ]),
      onTap: () => _say(at),
      trailing: LavkooMoreWidget(actions: <LavkooAction>[
        if (at > 0)
          LavkooAction(
              icon: Icons.arrow_upward_rounded,
              name: getTranslated('member_move_up', context)!,
              onTap: () => _move(at, -1)),
        if (at < _products.length - 1)
          LavkooAction(
              icon: Icons.arrow_downward_rounded,
              name: getTranslated('member_move_down', context)!,
              onTap: () => _move(at, 1)),
        LavkooAction(
            icon: Icons.edit_outlined,
            name: getTranslated('member_say_something', context)!,
            onTap: () => _say(at)),
        if (product.share case final String share)
          LavkooAction(
              icon: Icons.ios_share_rounded,
              name: getTranslated('member_share', context)!,
              onTap: () => shareOwnPage(context, share)),
        LavkooAction(
            icon: Icons.delete_outline_rounded,
            name: getTranslated('member_take_out', context)!,
            isDanger: true,
            onTap: () => _change(() => _products.removeAt(at))),
      ]),
    );
  }

  Widget _field(OwnLanguage language, String field, String word, int most) =>
      LavkooFieldWidget(
        key: ValueKey<String>('${language.code}.$field'),
        name: getTranslated(word, context)!,
        child: TextField(
          controller: _said[language.code]![field],
          textDirection: language.isWrittenFromTheRight
              ? TextDirection.rtl
              : TextDirection.ltr,
          maxLength: most,
          minLines: field == 'intro' ? 3 : 1,
          maxLines: field == 'intro' ? 3 : 1,
          decoration: const InputDecoration(counterText: ''),
        ),
      );
}
