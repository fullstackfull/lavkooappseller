import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_look.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The look of the page: what the shop leaves open, each with the answer of the shop as its first choice.
class OwnLookScreen extends StatefulWidget {
  const OwnLookScreen({super.key});

  @override
  State<OwnLookScreen> createState() => _OwnLookScreenState();
}

class _OwnLookScreenState extends State<OwnLookScreen> {
  static const String _asTheShop = '';

  /// Only what was touched here.
  final Map<String, String?> _chosen = <String, String?>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberController>().readLook();
    });
  }

  String? _valueOf(OwnLookSetting setting) =>
      _chosen.containsKey(setting.key) ? _chosen[setting.key] : setting.value;

  void _choose(OwnLookSetting setting, String? value) =>
      setState(() => _chosen[setting.key] = value);

  Future<void> _save(List<OwnLookSetting> settings) async {
    final MemberAnswer answer =
        await context.read<MemberController>().saveLook(<String, String?>{
      for (final OwnLookSetting setting in settings)
        setting.key: _valueOf(setting),
    });
    if (!mounted) return;
    tellMember(context, answer);
    if (!answer.isTaken) return;
    setState(_chosen.clear);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final List<OwnLookSetting>? settings = desk.look;

    return AskBeforeLeavingWidget(
      isChanged: _chosen.isNotEmpty,
      child: Scaffold(
        appBar: LavkooPageBarWidget(
            name: getTranslated('member_look', context)!,
            onBack: () => Navigator.of(context).maybePop()),
        bottomNavigationBar: settings == null
            ? null
            : LavkooBottomBarWidget(children: <Widget>[
                LavkooBusyButtonWidget(
                  text: getTranslated('member_keep_as_a_draft', context)!,
                  isBusy: desk.isBusy,
                  onPressed: _chosen.isEmpty ? null : () => _save(settings),
                ),
              ]),
        body: settings == null
            ? LavkooUnreadWidget(
                why: desk.whyNotRead(MemberPart.look),
                again: desk.readLook,
                waiting: const LavkooBonesWidget(count: 5),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: <Widget>[
                  for (final OwnLookSetting setting in settings)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: setting.isNumber
                          ? _number(setting)
                          : _choice(setting),
                    ),
                ],
              ),
      ),
    );
  }

  String _ofTheShop(OwnLookSetting setting) =>
      getTranslated('member_as_the_shop_has_it', context)!
          .replaceFirst('{answer}', setting.asTheShopHasIt);

  Widget _choice(OwnLookSetting setting) => LavkooSelectWidget<String>(
        label: setting.name,
        isNamedAbove: true,
        options: <String, String>{
          _asTheShop: _ofTheShop(setting),
          ...setting.choices,
        },
        chosen: _valueOf(setting) ?? _asTheShop,
        onChosen: (String value) =>
            _choose(setting, value == _asTheShop ? null : value),
      );

  Widget _number(OwnLookSetting setting) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? own = _valueOf(setting);
    final int value =
        (int.tryParse(own ?? '') ?? setting.ofTheShop ?? setting.least!)
            .clamp(setting.least!, setting.most!);

    return LavkooFieldWidget(
      name: setting.name,
      margin: EdgeInsets.zero,
      trailing: LavkooFigureText('$value%', size: 17, color: palette.text),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Slider(
            value: value.toDouble(),
            min: setting.least!.toDouble(),
            max: setting.most!.toDouble(),
            divisions: setting.most! - setting.least!,
            onChanged: (double to) => _choose(setting, '${to.round()}'),
          ),
          if (own == null)
            Text(_ofTheShop(setting),
                style: LavkooType.note.copyWith(color: palette.secondText))
          else
            TextButton(
              onPressed: () => _choose(setting, null),
              child: Text(_ofTheShop(setting)),
            ),
        ],
      ),
    );
  }
}
