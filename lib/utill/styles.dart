import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/app_glass.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

TextStyle get titilliumRegular => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeDefault,
);


TextStyle get titilliumSemiBold => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontSize: Dimensions.fontSizeLarge,
  fontWeight: FontWeight.w500,
);

TextStyle get titilliumBold => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w600,
);
TextStyle get titilliumItalic => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontStyle: FontStyle.italic,
);

TextStyle get robotoRegular => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeDefault,
);
TextStyle get robotoRegularMainHeadingAddProduct => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeDefault,
);

TextStyle get robotoRegularForAddProductHeading => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeSmall,
);

TextStyle get robotoTitleRegular => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeLarge,
);

TextStyle get robotoSmallTitleRegular => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontWeight: FontWeight.w400,
  fontSize: Dimensions.fontSizeSmall,
);

TextStyle get robotoBold => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w600,
);

TextStyle get robotoMedium => TextStyle(
  fontFamily: LavkooType.family,
  fontFamilyFallback: LavkooType.fallback,
  fontSize: Dimensions.fontSizeDefault,
  fontWeight: FontWeight.w500,
);


class ThemeShadow {
  static List<BoxShadow> getShadow(BuildContext context) => AppGlass.of(context).shadowSoft;
  static List<BoxShadow> getMediumShadow(BuildContext context) => AppGlass.of(context).shadowMedium;
  static List<BoxShadow> getStrongShadow(BuildContext context) => AppGlass.of(context).shadowStrong;
}

/// Shimmer placeholder colours that follow the active brightness, replacing the
/// hardcoded light-grey pair that glowed white in dark mode.
class ShimmerColors {
  static Color base(BuildContext context) => AppGlass.of(context).shimmerBase;
  static Color highlight(BuildContext context) => AppGlass.of(context).shimmerHighlight;
}
