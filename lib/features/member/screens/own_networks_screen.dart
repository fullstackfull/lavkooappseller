import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_networks.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where else a member is found: one field to a network, for the address there or the name alone. The server decides what is an address.
class OwnNetworksScreen extends StatefulWidget {
  const OwnNetworksScreen({super.key});

  @override
  State<OwnNetworksScreen> createState() => _OwnNetworksScreenState();
}

class _OwnNetworksScreenState extends State<OwnNetworksScreen> {
  late final OwnNetworks _networks =
      context.read<MemberController>().page!.networks!;
  late final Map<String, TextEditingController> _written =
      <String, TextEditingController>{
    for (final OwnNetwork one in _networks.fields)
      one.network: TextEditingController(text: one.address ?? '')
        ..addListener(_touch),
  };
  Map<String, String> _faults = const <String, String>{};
  bool _isChanged = false;

  @override
  void dispose() {
    for (final TextEditingController field in _written.values) {
      field.dispose();
    }
    super.dispose();
  }

  void _touch() {
    if (!_isChanged && mounted) setState(() => _isChanged = true);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final MemberAnswer answer =
        await context.read<MemberController>().saveNetworks(<String, String>{
      for (final MapEntry<String, TextEditingController> field
          in _written.entries)
        field.key: field.value.text.trim(),
    });
    if (!mounted) return;
    tellMember(context, answer);
    if (answer.isTaken) {
      setState(() => _isChanged = false);
      Navigator.of(context).pop();
      return;
    }
    setState(() => _faults = answer.faults);
  }

  @override
  Widget build(BuildContext context) => AskBeforeLeavingWidget(
        isChanged: _isChanged,
        child: Scaffold(
          appBar: LavkooPageBarWidget(
              name: getTranslated('member_networks', context)!,
              onBack: () => Navigator.of(context).maybePop()),
          bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
            LavkooBusyButtonWidget(
              text: getTranslated(
                  _networks.waits ? 'member_keep_as_a_draft' : 'save',
                  context)!,
              isBusy: context.watch<MemberController>().isBusy,
              onPressed: _isChanged ? _save : null,
            ),
          ]),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                    getTranslated(
                        _networks.waits
                            ? 'member_networks_wait_note'
                            : 'member_networks_at_once_note',
                        context)!,
                    style: LavkooType.note.copyWith(
                        height: 1.55,
                        color: LavkooPalette.of(context).secondText)),
              ),
              for (final OwnNetwork one in _networks.fields)
                LavkooFieldWidget(
                  name: one.name,
                  fault: _faults['networks.${one.network}'],
                  child: TextField(
                    controller: _written[one.network],
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    maxLength: 300,
                    decoration: const InputDecoration(
                        counterText: '',
                        hintText: '@name',
                        hintTextDirection: TextDirection.ltr),
                  ),
                ),
            ],
          ),
        ),
      );
}
