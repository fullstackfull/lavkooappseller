import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_name.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Pins the name badge of an employee to an issue, by the number the platform knows him by.
///
/// A number and nothing else: the server refuses anything that is not the id of a row, naming the field, and the keyboard is asked
/// for digits so that the refusal is the server's answer to a real mistake rather than to a stray character.
class PlatformAssigneeSheet extends StatefulWidget {
  const PlatformAssigneeSheet(
      {super.key, required this.issue, required this.onChosen});

  final PlatformSupportIssueModel issue;

  /// Gives the issue to the employee of this number and answers why not, where the server refuses.
  final Future<PlatformAdminFailure?> Function(int assignee) onChosen;

  @override
  State<PlatformAssigneeSheet> createState() => _PlatformAssigneeSheetState();
}

class _PlatformAssigneeSheetState extends State<PlatformAssigneeSheet> {
  final TextEditingController _assignee = TextEditingController();
  bool _isSent = false;
  PlatformAdminFailure? _refusal;

  @override
  void dispose() {
    _assignee.dispose();
    super.dispose();
  }

  int? get _number {
    final int? number = int.tryParse(_assignee.text.trim());

    return number != null && number > 0 ? number : null;
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('platform_admin_assign_support_issue', context)!,
        above: _refusal == null
            ? null
            : PlatformAdminFailureBanner(failure: _refusal!),
        actions: <Widget>[
          LavkooBusyButtonWidget(
            icon: Icons.badge_outlined,
            text: getTranslated('platform_admin_assign', context)!,
            isBusy: _isSent,
            onPressed: _number == null ? null : _send,
          ),
        ],
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(child: _BadgeOf(number: _number)),
              const SizedBox(height: 14),
              LavkooNameText(
                  widget.issue.subject ??
                      '${getTranslated('platform_admin_support_issue', context)!} #${widget.issue.id}',
                  align: TextAlign.center,
                  style: LavkooType.words(
                          16, FontWeight.w700, LavkooPalette.of(context).text)
                      .copyWith(height: 1.4)),
              const SizedBox(height: 4),
              Center(
                child: PlatformMarketNameWidget(widget.issue.market,
                    style: LavkooType.small
                        .copyWith(color: LavkooPalette.of(context).secondText)),
              ),
              const SizedBox(height: 18),
              LavkooFieldWidget(
                name: getTranslated('platform_admin_assignee_id', context)!,
                note: getTranslated('platform_admin_assignee_id_hint', context),
                isRequired: true,
                child: TextField(
                  controller: _assignee,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  onChanged: (_) => setState(() => _refusal = null),
                  onSubmitted: (_) => _number == null ? null : _send(),
                ),
              ),
            ]),
      );

  Future<void> _send() async {
    final int? assignee = _number;
    if (assignee == null || _isSent) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSent = true;
      _refusal = null;
    });
    final PlatformAdminFailure? refusal = await widget.onChosen(assignee);

    if (!mounted) return;
    if (refusal != null) {
      return setState(() {
        _isSent = false;
        _refusal = refusal;
      });
    }

    LavkooHaptics.success();
    Navigator.of(context).pop();
  }
}

/// The badge itself, with the number that is being typed on it.
class _BadgeOf extends StatelessWidget {
  const _BadgeOf({required this.number});

  final int? number;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);

    return ExcludeSemantics(
      child: SizedBox(
        width: 168,
        height: 108,
        child: Stack(alignment: Alignment.topCenter, children: <Widget>[
          Positioned.fill(
            top: 14,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: light.paperGradient,
                boxShadow: light.paneShadow,
                borderRadius: BorderRadius.circular(LavkooShape.inner),
                border: Border.all(color: palette.strongBorder),
              ),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.person_outline_rounded,
                        size: 34, color: palette.accent),
                    const SizedBox(width: 10),
                    Flexible(
                      child: LavkooFigureText(number == null ? '—' : '#$number',
                          size: 27, weight: 400),
                    ),
                  ]),
            ),
          ),
          Container(
            width: 34,
            height: 20,
            decoration: BoxDecoration(
              gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: palette.accent),
            ),
          ),
        ]),
      ),
    );
  }
}
