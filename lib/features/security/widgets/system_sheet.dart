import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tick_tiles_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/line_to_a_system_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

Future<void> showWebhookSheet(BuildContext context, SecurityController security,
        {WebhookModel? webhook}) =>
    showLavkooSheet<void>(
        context, (_) => _SystemSheet(security: security, system: webhook));

/// Asks before the shop stops telling a system anything.
Future<void> deleteSystem(BuildContext context, SecurityController security,
        WebhookModel system) =>
    showLavkooSheet<void>(
      context,
      (BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('delete_endpoint', context)!,
        action: getTranslated('delete', context)!,
        icon: Icons.delete_outline_rounded,
        isGrave: true,
        done: getTranslated('system_was_deleted', context)!,
        refused: getTranslated('nothing_was_changed', context)!,
        about: (BuildContext context, bool isDone) => _LineOnStage(
            name: system.name,
            line: isDone ? LineToASystem.unused : LineToASystem.of(system)),
        onDeed: () => security.deleteWebhook(system.id),
        child: Text(
            getTranslated('the_record_of_what_was_sent_stays', context)!,
            style: LavkooType.note.copyWith(
                height: 1.6, color: LavkooPalette.of(context).secondText)),
      ),
    );

/// Lays the line to a system: who it is, where it listens, and what it wants to hear of.
class _SystemSheet extends StatefulWidget {
  const _SystemSheet({required this.security, this.system});

  final SecurityController security;
  final WebhookModel? system;

  @override
  State<_SystemSheet> createState() => _SystemSheetState();
}

class _SystemSheetState extends State<_SystemSheet> {
  static const String _safely = 'https://';
  static const Map<String, IconData> _icons = <String, IconData>{
    'order': Icons.description_outlined,
    'product': Icons.shopping_basket_outlined,
    'payout': Icons.payments_outlined,
  };

  late final TextEditingController name =
      TextEditingController(text: widget.system?.name ?? '');
  late final TextEditingController url =
      TextEditingController(text: widget.system?.url ?? '');
  late final Set<String> _chosen = <String>{...?widget.system?.events};
  bool _isSaid = false;

  bool get _isNew => widget.system == null;
  bool get _hasName => name.text.trim().isNotEmpty;
  bool get _hasAddress =>
      url.text.trim().startsWith(_safely) &&
      (Uri.tryParse(url.text.trim())?.host.contains('.') ?? false);

  @override
  void dispose() {
    name.dispose();
    url.dispose();
    super.dispose();
  }

  bool _mayGo() {
    setState(() => _isSaid = true);
    return _hasName && _hasAddress && _chosen.isNotEmpty;
  }

  String? _fault(bool isGiven, String words) =>
      _isSaid && !isGiven ? getTranslated(words, context) : null;

  /// The key it checks our messages with lies on the page behind the sheet, for a system that is new.
  Future<String?> _lay() async {
    final String? refusal = await widget.security.saveWebhook(
      id: widget.system?.id,
      name: name.text.trim(),
      url: url.text.trim(),
      events: _chosen.toList(),
    );
    if (refusal == null && _isNew && mounted) Navigator.pop(context);

    return refusal;
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title:
            getTranslated(_isNew ? 'add_endpoint' : 'edit_endpoint', context)!,
        action: getTranslated('save', context)!,
        done: getTranslated('system_was_saved', context)!,
        refused: getTranslated('system_was_not_saved', context)!,
        filled: '${name.text}|${url.text}|${_chosen.join(' ')}',
        mayGo: _mayGo,
        onDeed: _lay,
        about: (BuildContext context, _) => _LineOnStage(
          name: name.text.trim().isEmpty
              ? getTranslated('name', context)!
              : name.text.trim(),
          line: _hasAddress && _chosen.isNotEmpty
              ? LineToASystem.arrives
              : LineToASystem.unused,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooFieldWidget(
              name: getTranslated('name', context)!,
              isRequired: true,
              fault: _fault(_hasName, 'write_the_name'),
              child: TextField(
                controller: name,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                    hintText: getTranslated('key_name_example', context)),
              ),
            ),
            LavkooFieldWidget(
              name: getTranslated('endpoint_address', context)!,
              isRequired: true,
              note: getTranslated('address_from_the_other_system', context),
              fault: _fault(_hasAddress, 'address_begins_safely'),
              child: TextField(
                controller: url,
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                    hintText: _safely, hintTextDirection: TextDirection.ltr),
              ),
            ),
            LavkooFieldWidget(
              name: getTranslated('tell_it_when', context)!,
              isRequired: true,
              margin: EdgeInsets.zero,
              fault: _fault(_chosen.isNotEmpty, 'choose_what_it_hears'),
              child: LavkooTickTilesWidget(ticks: <LavkooTick>[
                for (final String event in widget.security.events)
                  LavkooTick(
                    name: getTranslated(event, context)!,
                    icon: _icons[event.split('.').first] ??
                        Icons.notifications_none_rounded,
                    isOn: _chosen.contains(event),
                    onChanged: (bool isOn) => setState(() =>
                        isOn ? _chosen.add(event) : _chosen.remove(event)),
                  ),
              ]),
            ),
          ],
        ),
      );
}

class _LineOnStage extends StatelessWidget {
  const _LineOnStage({required this.name, required this.line});

  final String name;
  final LineToASystem line;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: <Widget>[
            LineToASystemWidget(line: line),
            LavkooNameText(name,
                maxLines: 1,
                style:
                    LavkooType.title.copyWith(color: LavkooPalette.dark.text)),
          ],
        ),
      );
}
