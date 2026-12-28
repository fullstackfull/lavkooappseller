import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The ready-made sections that can stand on the page of the draft that is open, each as the strip of a page it would be. The
/// one chosen is put last on it and its form is opened, for its words and its picture.
class PlatformThemePartsPage extends StatelessWidget {
  final PlatformAdminThemesController part;
  final String pageTitle;
  final VoidCallback onBack;
  final ValueChanged<int> onAdded;

  const PlatformThemePartsPage({
    super.key,
    required this.part,
    required this.pageTitle,
    required this.onBack,
    required this.onAdded,
  });

  Future<void> _add(BuildContext context, PlatformThemePart ready) async {
    int? added;
    await carryOutPlatformAct(
      context,
      part: part,
      title: getTranslated('platform_admin_add_section', context)!,
      question:
          '${ready.name}\n${getTranslated('platform_admin_add_section_question', context)!}',
      act: () async {
        added = await part.addPart(ready.key);
        return added != null;
      },
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (added != null) onAdded(added!);
  }

  @override
  Widget build(BuildContext context) => PlatformInsidePage(
        title: getTranslated('platform_admin_add_section', context)!,
        note: pageTitle,
        onBack: onBack,
        children: <Widget>[
          if (part.refusal case final PlatformAdminFailure refusal) ...<Widget>[
            PlatformAdminFailureBanner(failure: refusal),
            const SizedBox(height: 12),
          ],
          PlatformHeldView<List<PlatformThemePart>>(
            held: part.parts,
            onRetry: () => part.loadParts(force: true),
            builder: (BuildContext context, List<PlatformThemePart> parts) =>
                <Widget>[
              if (parts.isEmpty)
                PlatformAdminEmpty(
                    scene: LavkooScene.parcelOpen,
                    text: getTranslated(
                        'platform_admin_no_sections_to_add', context)!),
              for (final PlatformThemePart ready in parts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 26),
                  child: PlatformReadyPart(
                    ready: ready,
                    onAdd: part.isWriting ? null : () => _add(context, ready),
                  ),
                ),
            ],
          ),
        ],
      );
}

/// A ready-made section: the strip of the page it would be, what it is for, and the button that lays it on the draft.
class PlatformReadyPart extends StatelessWidget {
  final PlatformThemePart ready;
  final VoidCallback? onAdd;

  const PlatformReadyPart(
      {super.key, required this.ready, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CustomPaint(
            foregroundPainter: _PageEdges(palette.strongBorder),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(LavkooShape.inner),
                child: SizedBox(
                  height: 132,
                  child: ready.picture == null
                      ? const _Lines(count: 3)
                      : PlatformPicture(
                          address: ready.picture,
                          size: 132,
                          width: double.infinity,
                          isBare: true),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(ready.name,
              style: LavkooType.title.copyWith(color: palette.text)),
          const SizedBox(height: 2),
          Text(ready.about,
              style: LavkooType.note
                  .copyWith(height: 1.55, color: palette.mutedText)),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              style: platformActionStyle(context),
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label:
                  Text(getTranslated('platform_admin_add_to_draft', context)!),
            ),
          ),
        ]);
  }
}

/// A section with no picture of its own: its cards beside each other, as they would stand.
class _Lines extends StatelessWidget {
  final int count;

  const _Lines({required this.count});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ColoredBox(
      color: palette.surface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(spacing: 12, children: <Widget>[
          for (int each = 0; each < count; each++)
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: palette.surfaceAlt,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(40),
                                bottom: Radius.circular(8)),
                            border: Border.all(color: palette.border)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                        height: 5,
                        width: 44,
                        decoration: BoxDecoration(
                            color: palette.strongBorder,
                            borderRadius: BorderRadius.circular(3))),
                  ]),
            ),
        ]),
      ),
    );
  }
}

/// The two edges of a page that goes on above and below.
class _PageEdges extends CustomPainter {
  const _PageEdges(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    for (final double x in <double>[.6, size.width - .6]) {
      canvas.drawLine(
          Offset(x, 0),
          Offset(x, size.height),
          Paint()
            ..strokeWidth = 1.2
            ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  colour.withValues(alpha: 0),
                  colour,
                  colour,
                  colour.withValues(alpha: 0)
                ]).createShader(Offset.zero & size));
    }
  }

  @override
  bool shouldRepaint(_PageEdges old) => old.colour != colour;
}
