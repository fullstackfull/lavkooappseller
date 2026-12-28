import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the app waits with while an answer of the platform is on its way.
class PlatformAdminLoader extends StatelessWidget {
  const PlatformAdminLoader({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: LavkooBusyMarkWidget(
            size: 36, color: LavkooPalette.of(context).accent),
      );
}

/// A call that came to nothing, said once, with the way out.
class PlatformAdminFailureView extends StatelessWidget {
  const PlatformAdminFailureView(
      {super.key,
      required this.failure,
      this.onRetry,
      this.onBackToAllMarkets});

  final PlatformAdminFailure failure;

  /// Asking again. Not offered for what the grant does not include: it would only be refused again.
  final VoidCallback? onRetry;

  /// The way out of a market the viewer may not see.
  final VoidCallback? onBackToAllMarkets;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: _Said(
            scene: PlatformAdminTexts.failureScene(failure),
            sign: PlatformAdminTexts.failureIcon(failure),
            title: PlatformAdminTexts.failureTitle(context, failure),
            note: PlatformAdminTexts.failureHint(context, failure),
            action: _wayOut(context),
          ),
        ),
      );

  Widget? _wayOut(BuildContext context) {
    final bool isAboutTheMarket =
        failure.kind == PlatformAdminFailureKind.marketNotAllowed;
    if (isAboutTheMarket && onBackToAllMarkets != null) {
      return ElevatedButton(
        onPressed: onBackToAllMarkets,
        child:
            Text(getTranslated('platform_admin_back_to_all_markets', context)!),
      );
    }

    final bool isRefused = isAboutTheMarket ||
        failure.kind == PlatformAdminFailureKind.capabilityNotAllowed;
    if (isRefused || onRetry == null) return null;

    return ElevatedButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded, size: 20),
      label: Text(getTranslated('retry', context)!),
    );
  }
}

/// A scene, what it says, and what can be done about it.
class _Said extends StatelessWidget {
  const _Said(
      {required this.scene,
      required this.title,
      this.sign,
      this.note,
      this.action});

  final LavkooScene scene;
  final IconData? sign;
  final String title;
  final String? note;
  final Widget? action;

  static const double _height = 118;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      Stack(alignment: Alignment.bottomCenter, children: <Widget>[
        LavkooSceneWidget(scene, size: _height),
        if (sign != null)
          PositionedDirectional(
              end: 0,
              bottom: 4,
              child: PlatformAdminEmblem(icon: sign!, size: 32)),
      ]),
      const SizedBox(height: 10),
      Text(title,
          textAlign: TextAlign.center,
          style: LavkooType.words(16.5, FontWeight.w800, palette.text)
              .copyWith(height: 1.5)),
      if (note != null) ...<Widget>[
        const SizedBox(height: 4),
        Text(note!,
            textAlign: TextAlign.center,
            style: LavkooType.note
                .copyWith(height: 1.6, color: palette.mutedText)),
      ],
      if (action != null) ...<Widget>[const SizedBox(height: 16), action!],
    ]);
  }
}

/// The sign of a thing in a small round of its own.
class PlatformAdminEmblem extends StatelessWidget {
  const PlatformAdminEmblem(
      {super.key, required this.icon, this.color, this.size = 42});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.surface,
        shape: BoxShape.circle,
        border: Border.all(color: palette.strongBorder),
      ),
      child:
          Icon(icon, size: size * .5, color: color ?? palette.secondText),
    );
  }
}

/// What a page says when it has nothing to list, or needs a choice first.
class PlatformAdminEmpty extends StatelessWidget {
  const PlatformAdminEmpty(
      {super.key,
      required this.text,
      this.scene = LavkooScene.shelf,
      this.note,
      this.action});

  final String text;
  final LavkooScene scene;
  final String? note;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child:
                _Said(scene: scene, title: text, note: note, action: action),
          ),
        ),
      );
}

/// The button of the one thing a panel of the shell is there to do.
ButtonStyle platformActionStyle(BuildContext context, {Color? color}) {
  final LavkooPalette palette = LavkooPalette.of(context);

  return TextButton.styleFrom(
    foregroundColor: color ?? palette.text,
    backgroundColor: color?.withValues(alpha: .1) ?? palette.fill,
    minimumSize: const Size(0, 44),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    textStyle: LavkooType.label,
    shape: const StadiumBorder(),
  );
}

/// A line of context above the content: a note that is not an error.
class PlatformAdminNote extends StatelessWidget {
  const PlatformAdminNote(
      {super.key,
      required this.text,
      this.icon = Icons.info_outline,
      this.onDismiss});

  final String text;
  final IconData icon;

  /// Puts the note away. Without it the note stays.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) => LavkooNoticeWidget(
        icon: icon,
        color: LavkooPalette.of(context).warning,
        margin: EdgeInsets.zero,
        child:
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(child: Text(text)),
          if (onDismiss != null)
            InkWell(
              onTap: onDismiss,
              customBorder: const CircleBorder(),
              child: SizedBox.square(
                dimension: 44,
                child: Icon(Icons.close,
                    size: 20, semanticLabel: getTranslated('dismiss', context)),
              ),
            ),
        ]),
      );
}

/// One pane of the shell.
class PlatformAdminPanel extends StatelessWidget {
  const PlatformAdminPanel(
      {super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: LavkooPaneWidget(padding: padding, child: child),
      );
}

/// A heading, what goes under it, and optionally the verdict that answers it in the same line.
class PlatformAdminPanelHeading extends StatelessWidget {
  const PlatformAdminPanelHeading(
      {super.key, required this.title, required this.children, this.beside});

  final String title;
  final Widget? beside;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Row(children: <Widget>[
          Expanded(
            child: Text(title,
                style: LavkooType.title.copyWith(
                    height: 1.4, color: LavkooPalette.of(context).text)),
          ),
          if (beside != null) beside!,
        ]),
        const SizedBox(height: 6),
        ...children,
      ]);
}

/// One word about a row, in the colour of how the row stands. It breaks onto a second line rather than losing a letter, because
/// a state may be one the app has never heard of; so it is laid in a `Wrap` and never in a `Row`.
class PlatformAdminTag extends StatelessWidget {
  const PlatformAdminTag({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            color: color.withValues(alpha: .13),
            borderRadius: BorderRadius.circular(LavkooShape.input)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Text(label,
              style: LavkooType.small.copyWith(height: 1.3, color: color)),
        ),
      );
}

/// A failure of a screen that still has what it showed a moment ago: it is said above the figures, and they stay where they were.
class PlatformAdminFailureBanner extends StatelessWidget {
  const PlatformAdminFailureBanner(
      {super.key, required this.failure, this.message});

  final PlatformAdminFailure failure;

  /// What to say instead of the failure's own title, where the screen knows better.
  final String? message;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: LavkooNoticeWidget(
          icon: PlatformAdminTexts.failureIcon(failure),
          color: LavkooPalette.of(context).error,
          margin: EdgeInsets.zero,
          child: Text(
              message ?? PlatformAdminTexts.failureTitle(context, failure)),
        ),
      );
}

/// How old the figures of a page are, beside a small lamp that burns where they were counted for this very look at them.
class PlatformAgeWidget extends StatelessWidget {
  const PlatformAgeWidget({super.key, required this.at, this.isLive = false, this.isSaved = false});

  final DateTime? at;
  final bool isLive;

  /// Whether they are kept from an earlier look, which is then said in words.
  final bool isSaved;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: <Widget>[
          if (isLive) _Lamp(color: palette.successMark),
          Flexible(
            child: Text(
              PlatformAdminTexts.age(context, at, isSaved: isSaved),
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.mutedText),
            ),
          ),
        ]);
  }
}

class _Lamp extends StatelessWidget {
  const _Lamp({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: getTranslated('platform_admin_live', context),
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(color: color.withValues(alpha: .7), blurRadius: 7),
            ],
          ),
        ),
      );
}
