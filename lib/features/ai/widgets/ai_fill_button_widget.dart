import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Has the assistant fill in a part of the form. It is not there at all in a shop without the assistant.
class AiFillButtonWidget extends StatelessWidget {
  const AiFillButtonWidget({
    super.key,
    required this.isBusy,
    required this.onTap,
    this.about,
  });

  final bool isBusy;
  final VoidCallback onTap;

  /// What it fills in, for whoever hears the page.
  final String? about;

  static bool isOffered(BuildContext context) =>
      Provider.of<SplashController>(context, listen: false)
          .configModel
          ?.isAiFeatureActive ==
      1;

  @override
  Widget build(BuildContext context) {
    if (!isOffered(context)) return const SizedBox();
    final LavkooPalette palette = LavkooPalette.of(context);

    return isBusy
        ? const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: AiAtWorkWidget())
        : TextButton.icon(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: palette.primary,
              backgroundColor: palette.accent.withValues(alpha: .18),
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            icon: const Icon(Icons.auto_awesome_rounded, size: 17),
            label: Text(getTranslated('generate', context) ?? '',
                semanticsLabel: about == null
                    ? null
                    : '${getTranslated('generate', context)}: $about',
                style: robotoMedium.copyWith(
                    fontSize: 13.5, color: palette.primary)),
          );
  }
}

/// The assistant is writing.
class AiAtWorkWidget extends StatelessWidget {
  const AiAtWorkWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Shimmer.fromColors(
      baseColor: palette.primary,
      highlightColor: palette.accent,
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        const Icon(Icons.auto_awesome_rounded, size: 17),
        const SizedBox(width: 6),
        Text(getTranslated('generating', context) ?? '',
            style: robotoBold.copyWith(fontSize: 13.5)),
      ]),
    );
  }
}
