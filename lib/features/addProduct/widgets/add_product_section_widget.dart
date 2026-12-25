import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One subject of the product form on its own slab: its name, a line about it, and its fields one
/// under the other. What the assistant fills in shimmers while it writes.
class AddProductSectionWidget extends StatelessWidget {
  const AddProductSectionWidget({
    super.key,
    this.title,
    this.subTitle,
    this.media,
    required this.childrens,
    this.aiWidget,
    this.isAiGenerating = false,
    this.button,
    this.isRequired = false,
    this.index,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 12),
  });

  final String? title;
  final String? subTitle;

  /// The upload this section takes, by its name in the server's table; what fits it is then written in the place of [subTitle].
  final String? media;
  final List<Widget> childrens;
  final Widget? aiWidget;
  final bool isAiGenerating;

  /// What turns the whole subject on or off, beside its name.
  final Widget? button;
  final bool isRequired;
  final int? index;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    final Widget slab = LavkooCardWidget(
      margin: margin,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (title != null)
              Row(children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text.rich(
                      TextSpan(children: <InlineSpan>[
                        TextSpan(text: title),
                        if (isRequired)
                          TextSpan(
                              text: ' *',
                              style: TextStyle(color: palette.error)),
                      ]),
                      style: robotoBold.copyWith(
                          fontSize: 16, color: palette.text),
                    ),
                  ),
                ),
                if (aiWidget != null && AiFillButtonWidget.isOffered(context))
                  aiWidget!,
                if (button != null) button!,
              ]),
            if (media != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: MediaGuidanceWidget(of: media!, otherwise: subTitle),
              )
            else if (subTitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(subTitle!,
                    style: robotoRegular.copyWith(
                        fontSize: 12.5,
                        height: 1.5,
                        color: palette.mutedText)),
              ),
            if (childrens.isNotEmpty) ...<Widget>[
              if (title != null) const SizedBox(height: 16),
              ShimmerOverlayWrapper(
                isActive: isAiGenerating,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: childrens),
              ),
            ],
          ]),
    );

    return index == null ? slab : slab.animateSectionEntrance(index: index!);
  }
}

class ShimmerOverlayWrapper extends StatelessWidget {
  const ShimmerOverlayWrapper(
      {super.key, required this.child, this.isActive = false});

  final Widget child;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Stack(children: <Widget>[
      child,
      if (isActive)
        Positioned.fill(
          child: Opacity(
            opacity: .3,
            child: Shimmer.fromColors(
              baseColor: palette.accent,
              highlightColor: palette.surface,
              child: ColoredBox(color: palette.surface),
            ),
          ),
        ),
    ]);
  }
}
