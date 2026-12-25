import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_asset_image_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class NoDataScreen extends StatelessWidget {
  final String? title;
  final Color? color;
  final String? image;
  final EdgeInsets? padding;
  const NoDataScreen({super.key, this.title, this.color, this.image, this.padding});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: _CenterWidget(
        isCenter: padding == null,
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [

            _Emblem(image: image),
            Padding( padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Text(title != null ? getTranslated(title, context)!:
                getTranslated('nothing_found', context)!,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: color ?? LavkooPalette.of(context).mutedText),
                textAlign: TextAlign.center,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CenterWidget extends StatelessWidget {
  final bool isCenter;
  final Widget child;
  const _CenterWidget({required this.isCenter, required this.child});

  @override
  Widget build(BuildContext context) {
    return isCenter ? Center(child: child) : child;
  }
}

/// The picture of the page that has nothing to show or, without one, the monogram on a quiet disc.
class _Emblem extends StatelessWidget {
  const _Emblem({required this.image});

  final String? image;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return ExcludeSemantics(
      child: Container(
        width: 112,
        height: 112,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: palette.surfaceAlt.withValues(alpha: .6),
            shape: BoxShape.circle,
            border: Border.all(color: palette.accent.withValues(alpha: .4))),
        child: image == null
            ? SvgPicture.asset(
                'assets/svg/lavkoo-monogram-${isDark ? 'ivory' : 'green'}.svg',
                width: 58)
            : CustomAssetImageWidget(image!, width: 56, height: 56),
      ),
    );
  }
}
