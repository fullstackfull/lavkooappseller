import 'dart:ui';

import 'package:flutter/material.dart';

/// The app's glass + elevation design tokens.
///
/// Registered as a [ThemeExtension] so every surface reads its blur, tint,
/// border and shadow from the active theme instead of hardcoding colours that
/// only work in one brightness.
@immutable
class AppGlass extends ThemeExtension<AppGlass> {
  /// Fill painted on top of the blurred backdrop.
  final Color tint;

  /// Slightly stronger fill for surfaces that must stay readable over photos.
  final Color solidTint;

  /// Hairline that gives a glass panel its edge.
  final Color border;

  /// Bright edge along the top of a panel, mimicking light catching glass.
  final Color highlight;

  /// Backdrop blur strength.
  final double blur;

  /// Three elevation tiers, from a resting card to a floating sheet.
  final List<BoxShadow> shadowSoft;
  final List<BoxShadow> shadowMedium;
  final List<BoxShadow> shadowStrong;

  /// Ambient wash painted behind the app shell.
  final List<Color> ambientColors;

  /// Brand gradient used on primary actions and hero numbers.
  final List<Color> brandGradient;

  /// Semantic gradients for status surfaces.
  final List<Color> successGradient;
  final List<Color> warningGradient;
  final List<Color> dangerGradient;
  final List<Color> infoGradient;

  /// Shimmer placeholder colours that follow the active brightness.
  final Color shimmerBase;
  final Color shimmerHighlight;

  const AppGlass({
    required this.tint,
    required this.solidTint,
    required this.border,
    required this.highlight,
    required this.blur,
    required this.shadowSoft,
    required this.shadowMedium,
    required this.shadowStrong,
    required this.ambientColors,
    required this.brandGradient,
    required this.successGradient,
    required this.warningGradient,
    required this.dangerGradient,
    required this.infoGradient,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  static const AppGlass lightTokens = AppGlass(
    tint: Color(0xA3FFFDF7),
    solidTint: Color(0xFFFFFDF7),
    border: Color(0xFFDDD7C5),
    highlight: Color(0xB3FFFFFF),
    blur: 14,
    shadowSoft: [
      BoxShadow(color: Color(0x0F0B2E22), blurRadius: 26, offset: Offset(0, 9)),
    ],
    shadowMedium: [
      BoxShadow(
          color: Color(0x140B2E22), blurRadius: 30, offset: Offset(0, 11)),
    ],
    shadowStrong: [
      BoxShadow(
          color: Color(0x240B2E22), blurRadius: 40, offset: Offset(0, 18)),
    ],
    ambientColors: [Color(0xFFFBF9F1), Color(0xFFF7F4EA), Color(0xFFF3EEDF)],
    brandGradient: [Color(0xFF053522), Color(0xFF1E5B4C)],
    successGradient: [Color(0xFF1E5B4C), Color(0xFF1E5B4C)],
    warningGradient: [Color(0xFF8A5200), Color(0xFF8A5200)],
    dangerGradient: [Color(0xFFA8283A), Color(0xFFA8283A)],
    infoGradient: [Color(0xFF4D6358), Color(0xFF4D6358)],
    shimmerBase: Color(0xFFE7E2D3),
    shimmerHighlight: Color(0xFFFAF8F0),
  );

  static const AppGlass darkTokens = AppGlass(
    tint: Color(0xA30A3024),
    solidTint: Color(0xFF0A3325),
    border: Color(0xFF235141),
    highlight: Color(0x33FFFFFF),
    blur: 14,
    shadowSoft: [
      BoxShadow(color: Color(0x38000000), blurRadius: 26, offset: Offset(0, 9)),
    ],
    shadowMedium: [
      BoxShadow(
          color: Color(0x4D000000), blurRadius: 30, offset: Offset(0, 11)),
    ],
    shadowStrong: [
      BoxShadow(
          color: Color(0x80000000), blurRadius: 40, offset: Offset(0, 18)),
    ],
    ambientColors: [Color(0xFF06291F), Color(0xFF04231A), Color(0xFF031D15)],
    brandGradient: [Color(0xFF0E4534), Color(0xFF1C6350)],
    successGradient: [Color(0xFF8FD0B4), Color(0xFF8FD0B4)],
    warningGradient: [Color(0xFFF0C070), Color(0xFFF0C070)],
    dangerGradient: [Color(0xFFFFB3BC), Color(0xFFFFB3BC)],
    infoGradient: [Color(0xFFB9C7BC), Color(0xFFB9C7BC)],
    shimmerBase: Color(0xFF17483A),
    shimmerHighlight: Color(0xFF0F3A2C),
  );

  /// Tokens for the active theme, with a light-mode default so a widget used
  /// outside a themed subtree still renders sensibly.
  static AppGlass of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.extension<AppGlass>() ??
        (theme.brightness == Brightness.dark ? darkTokens : lightTokens);
  }

  /// The blur filter matching [blur].
  ImageFilter get blurFilter => ImageFilter.blur(sigmaX: blur, sigmaY: blur);

  /// A top-left to bottom-right sheen used as a glass panel's fill.
  LinearGradient get sheen => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [highlight, tint],
      );

  @override
  AppGlass copyWith({
    Color? tint,
    Color? solidTint,
    Color? border,
    Color? highlight,
    double? blur,
    List<BoxShadow>? shadowSoft,
    List<BoxShadow>? shadowMedium,
    List<BoxShadow>? shadowStrong,
    List<Color>? ambientColors,
    List<Color>? brandGradient,
    List<Color>? successGradient,
    List<Color>? warningGradient,
    List<Color>? dangerGradient,
    List<Color>? infoGradient,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppGlass(
      tint: tint ?? this.tint,
      solidTint: solidTint ?? this.solidTint,
      border: border ?? this.border,
      highlight: highlight ?? this.highlight,
      blur: blur ?? this.blur,
      shadowSoft: shadowSoft ?? this.shadowSoft,
      shadowMedium: shadowMedium ?? this.shadowMedium,
      shadowStrong: shadowStrong ?? this.shadowStrong,
      ambientColors: ambientColors ?? this.ambientColors,
      brandGradient: brandGradient ?? this.brandGradient,
      successGradient: successGradient ?? this.successGradient,
      warningGradient: warningGradient ?? this.warningGradient,
      dangerGradient: dangerGradient ?? this.dangerGradient,
      infoGradient: infoGradient ?? this.infoGradient,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  static List<Color> _lerpColors(List<Color> a, List<Color> b, double t) {
    final int length = a.length < b.length ? a.length : b.length;
    return List<Color>.generate(
        length, (i) => Color.lerp(a[i], b[i], t) ?? b[i]);
  }

  @override
  AppGlass lerp(ThemeExtension<AppGlass>? other, double t) {
    if (other is! AppGlass) return this;
    return AppGlass(
      tint: Color.lerp(tint, other.tint, t)!,
      solidTint: Color.lerp(solidTint, other.solidTint, t)!,
      border: Color.lerp(border, other.border, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      blur: lerpDouble(blur, other.blur, t) ?? blur,
      shadowSoft:
          BoxShadow.lerpList(shadowSoft, other.shadowSoft, t) ?? shadowSoft,
      shadowMedium: BoxShadow.lerpList(shadowMedium, other.shadowMedium, t) ??
          shadowMedium,
      shadowStrong: BoxShadow.lerpList(shadowStrong, other.shadowStrong, t) ??
          shadowStrong,
      ambientColors: _lerpColors(ambientColors, other.ambientColors, t),
      brandGradient: _lerpColors(brandGradient, other.brandGradient, t),
      successGradient: _lerpColors(successGradient, other.successGradient, t),
      warningGradient: _lerpColors(warningGradient, other.warningGradient, t),
      dangerGradient: _lerpColors(dangerGradient, other.dangerGradient, t),
      infoGradient: _lerpColors(infoGradient, other.infoGradient, t),
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }
}
