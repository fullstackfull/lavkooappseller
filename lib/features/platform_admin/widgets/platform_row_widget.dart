import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One line of a list of the shell: the sign of what it is, its name with the word on how it stands
/// beside it, and its facts in quieter letters under them.
class PlatformRowWidget extends StatelessWidget {
  const PlatformRowWidget({
    super.key,
    required this.title,
    required this.facts,
    this.icon,
    this.tone,
    this.tags = const <Widget>[],
    this.below = const <Widget>[],
  });

  /// Left out where every line of the list would wear the same one.
  final IconData? icon;
  final Color? tone;
  final String title;

  /// Laid in a wrap with the title: a state the app has never heard of may be any length.
  final List<Widget> tags;
  final List<String> facts;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminPanel(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (icon != null) ...[
          PlatformAdminEmblem(icon: icon!, color: tone),
          const SizedBox(width: 12),
        ],
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title,
                    style:
                        robotoBold.copyWith(fontSize: 15, color: palette.text)),
                ...tags,
              ],
            ),
            for (final String fact in facts)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(fact,
                    style: robotoRegular.copyWith(
                        fontSize: 13.5, height: 1.5, color: palette.mutedText)),
              ),
            ...below,
          ]),
        ),
      ]),
    );
  }
}
