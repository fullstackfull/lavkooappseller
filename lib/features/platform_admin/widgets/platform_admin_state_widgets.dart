import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The spinner of the app, centred.
class PlatformAdminLoader extends StatelessWidget {
  const PlatformAdminLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
          valueColor:
              AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
    );
  }
}

/// A call that came to nothing, said once, with the way out.
///
/// The no-connection look is the one the splash screen already has: the icon, a
/// title, one line of what to do, and Retry.
class PlatformAdminFailureView extends StatelessWidget {
  final PlatformAdminFailure failure;

  /// Asking again. Not offered for a market the viewer may not see.
  final VoidCallback? onRetry;

  /// The way out of a market the viewer may not see.
  final VoidCallback? onBackToAllMarkets;

  const PlatformAdminFailureView(
      {super.key,
      required this.failure,
      this.onRetry,
      this.onBackToAllMarkets});

  @override
  Widget build(BuildContext context) {
    final String? hint = PlatformAdminTexts.failureHint(context, failure);
    final bool notAllowed =
        failure.kind == PlatformAdminFailureKind.marketNotAllowed;

    // Asking again for what the grant does not include would only be refused again.
    final bool refused = notAllowed ||
        failure.kind == PlatformAdminFailureKind.capabilityNotAllowed;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          PlatformAdminEmblem(
              icon: PlatformAdminTexts.failureIcon(failure), size: 72),
          const SizedBox(height: Dimensions.paddingSize),
          Text(
            PlatformAdminTexts.failureTitle(context, failure),
            textAlign: TextAlign.center,
            style: titilliumSemiBold.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
          if (hint != null) ...[
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: robotoRegular.copyWith(
                  color: Theme.of(context).hintColor,
                  fontSize: 13.5),
            ),
          ],
          const SizedBox(height: Dimensions.paddingSizeLarge),
          if (notAllowed && onBackToAllMarkets != null)
            ElevatedButton(
              onPressed: onBackToAllMarkets,
              child: Text(getTranslated(
                  'platform_admin_back_to_all_markets', context)!),
            )
          else if (!refused && onRetry != null)
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded,
                  size: Dimensions.iconSizeDefault),
              label: Text(getTranslated('retry', context)!),
            ),
        ]),
      ),
    );
  }
}

/// The sign of a thing in a soft round: at the head of a row, and large over an empty page.
class PlatformAdminEmblem extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double size;

  const PlatformAdminEmblem(
      {super.key, required this.icon, this.color, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final Color color = this.color ?? LavkooPalette.of(context).primary;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: color.withValues(alpha: .09), shape: BoxShape.circle),
      child: Icon(icon, size: size * .48, color: color),
    );
  }
}

/// What a page says when it has nothing to list, or needs a choice first.
class PlatformAdminEmpty extends StatelessWidget {
  final String text;
  final IconData icon;

  const PlatformAdminEmpty(
      {super.key, required this.text, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          PlatformAdminEmblem(icon: icon, size: 72),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(
                fontSize: 14.5,
                height: 1.6,
                color: LavkooPalette.of(context).mutedText),
          ),
        ]),
      );
}

/// The button of the one thing a panel of the shell is there to do.
ButtonStyle platformActionStyle(BuildContext context, {Color? color}) {
  final Color ink = color ?? LavkooPalette.of(context).primary;

  return TextButton.styleFrom(
    foregroundColor: ink,
    backgroundColor: ink.withValues(alpha: .09),
    minimumSize: const Size(0, 44),
    padding: const EdgeInsets.symmetric(horizontal: 14),
  );
}

/// A line of context above the content: a note that is not an error.
class PlatformAdminNote extends StatelessWidget {
  final String text;
  final IconData icon;

  /// Puts the note away. Without it the note stays.
  final VoidCallback? onDismiss;

  const PlatformAdminNote(
      {super.key,
      required this.text,
      this.icon = Icons.info_outline,
      this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon,
            size: Dimensions.iconSizeDefault,
            color: Theme.of(context).primaryColor),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(
            child: Text(text,
                style: robotoRegular.copyWith(
                    fontSize: 13.5))),
        if (onDismiss != null)
          InkWell(
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(Dimensions.radiusPill),
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeVeryTiny),
              child: Icon(Icons.close,
                  size: Dimensions.iconSizeDefault,
                  semanticLabel: getTranslated('dismiss', context)),
            ),
          ),
      ]),
    );
  }
}

/// One bordered panel, drawn as the shell's other cards are.
///
/// The three drill-downs whose answer is a market's STATE rather than a list --
/// its delivery, its configuration, its summary -- are each built of these, so
/// the box is here and not copied into each of them.
class PlatformAdminPanel extends StatelessWidget {
  final Widget child;

  const PlatformAdminPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: LavkooShape.paper(context),
        child: child,
      );
}

/// A heading, what goes under it, and optionally one thing beside it.
///
/// [beside] is for a verdict that belongs to the heading rather than to a row --
/// whether a market's policies are ready, whether its theme is -- so that the
/// answer is in the same line as the question.
class PlatformAdminPanelHeading extends StatelessWidget {
  final String title;
  final Widget? beside;
  final List<Widget> children;

  const PlatformAdminPanelHeading(
      {super.key, required this.title, required this.children, this.beside});

  @override
  Widget build(BuildContext context) {
    final Widget? beside = this.beside;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: Text(title,
              style: robotoBold.copyWith(
                  fontSize: 16, color: LavkooPalette.of(context).text)),
        ),
        if (beside != null) beside,
      ]),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
      ...children,
    ]);
  }
}

/// One word about a row, in a coloured pill: a status, a market, a severity.
///
/// It is laid out to be put in a `Wrap` and not in a `Row`, which is what the
/// alert and audit tiles already do, because a pill has no width of its own to
/// promise: its word is a status the server may send that this app has never
/// heard of, drawn at whatever text size the reader has chosen. In a `Row` that
/// word overflows the tile on a narrow phone at twice the text size -- measured,
/// 820 pixels past a 258-pixel tile -- and in a `Wrap` it takes a line of its
/// own instead, still whole, which is what a status has to be.
class PlatformAdminTag extends StatelessWidget {
  const PlatformAdminTag({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeSmall,
            vertical: Dimensions.paddingSizeOrder),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(Dimensions.radiusPill),
            border: Border.all(color: color.withValues(alpha: .25))),
        child: Text(label,
            style: robotoMedium.copyWith(
                fontSize: 12.5, color: color)),
      );
}

/// A failure of a screen that still has what it showed a moment ago: the failure
/// is said above it, and the figures stay where they were.
class PlatformAdminFailureBanner extends StatelessWidget {
  final PlatformAdminFailure failure;

  /// What to say instead of the failure's own title, where the screen knows better.
  final String? message;

  const PlatformAdminFailureBanner(
      {super.key, required this.failure, this.message});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(PlatformAdminTexts.failureIcon(failure),
            size: Dimensions.iconSizeDefault, color: color),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(
          child: Text(
            message ?? PlatformAdminTexts.failureTitle(context, failure),
            style: robotoRegular.copyWith(
                fontSize: 13.5, color: color),
          ),
        ),
      ]),
    );
  }
}
