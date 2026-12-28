import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/helper/copy_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The one moment a key exists: nobody can read it again, so it lies in the light until whoever asked for it
/// says that they have it.
class FreshCredentialWidget extends StatelessWidget {
  const FreshCredentialWidget({
    super.key,
    required this.credential,
    required this.isKey,
    required this.onSaved,
  });

  final String credential;

  /// Whether it opens the shop, or only signs what is sent to another system.
  final bool isKey;
  final VoidCallback onSaved;

  static const EdgeInsets _buttonPadding = EdgeInsets.symmetric(horizontal: 10);

  @override
  Widget build(BuildContext context) {
    const Color ink = LavkooLight.onSandLamp;

    return LavkooPaneWidget(
      kind: LavkooPaneKind.lamp,
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
              getTranslated(
                  isKey ? 'copy_this_key_now' : 'copy_this_secret_now',
                  context)!,
              style: LavkooType.title.copyWith(color: ink)),
          const SizedBox(height: 4),
          Text(getTranslated('it_is_not_shown_again', context)!,
              style: LavkooType.note.copyWith(height: 1.5, color: ink)),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LavkooShape.inner),
              border: Border.all(color: ink.withValues(alpha: .34)),
            ),
            child: SelectableText(credential,
                textDirection: TextDirection.ltr,
                style: LavkooType.words(15, FontWeight.w600, ink)
                    .copyWith(height: 1.6, letterSpacing: .3)),
          ),
          Row(spacing: 10, children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    padding: _buttonPadding,
                    backgroundColor: ink,
                    foregroundColor: LavkooPalette.dark.text),
                onPressed: () => copyNumber(context, credential),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(getTranslated('copy', context)!),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                    padding: _buttonPadding,
                    foregroundColor: ink,
                    side: BorderSide(color: ink.withValues(alpha: .5))),
                onPressed: onSaved,
                child: Text(getTranslated('i_have_saved_it', context)!),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
