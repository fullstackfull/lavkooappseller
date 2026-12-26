import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/theme/app_glass.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// LAVKOO Signature Glass, by day or by night, in the letters of the language being read.
///
/// The names the pages of this app read their colours by (`cardColor`, `hintColor`, `highlightColor`,
/// the scheme's `outline` and containers) are given the role they are used for here, which is not
/// always the one Material gave them.
ThemeData lavkooTheme(Brightness brightness, {required String languageCode}) =>
    _made[(brightness, languageCode)] ??= _make(brightness, languageCode);

final Map<(Brightness, String), ThemeData> _made =
    <(Brightness, String), ThemeData>{};

ThemeData _make(Brightness brightness, String languageCode) {
  final LavkooPalette palette = LavkooPalette.inBrightness(brightness);
  final bool isDark = brightness == Brightness.dark;
  final String family =
      languageCode == 'ar' ? LavkooType.arabic : LavkooType.latin;
  final RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LavkooShape.button));
  const Size buttonSize = Size(64, LavkooShape.touch);
  final TextStyle buttonText = TextStyle(
      fontFamily: family,
      fontFamilyFallback: LavkooType.fallback,
      fontSize: 15,
      fontWeight: FontWeight.w700);

  TextStyle words(double size, FontWeight weight, Color color) => TextStyle(
      fontSize: size, fontWeight: weight, color: color, letterSpacing: 0);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: family,
    fontFamilyFallback: LavkooType.fallback,
    primaryColor: palette.primary,
    highlightColor: palette.surface,
    hintColor: palette.mutedText,
    disabledColor: palette.mutedText,
    canvasColor: palette.surface,
    cardColor: palette.surface,
    dividerColor: palette.border,
    secondaryHeaderColor: palette.surfaceAlt,
    splashColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
    // The page's own colour is painted once, behind the whole app, by AmbientBackground.
    scaffoldBackgroundColor: Colors.transparent,
    iconTheme: IconThemeData(color: palette.text),
    textTheme: TextTheme(
      headlineLarge: words(24, FontWeight.w700, palette.mutedText),
      headlineMedium: words(20, FontWeight.w700, palette.mutedText),
      titleLarge: words(20, FontWeight.w700, palette.text),
      titleMedium: words(16, FontWeight.w500, palette.text),
      titleSmall: words(14, FontWeight.w500, palette.text),
      bodyLarge: words(16, FontWeight.w400, palette.text),
      bodyMedium: words(14, FontWeight.w400, palette.text),
      bodySmall: words(12, FontWeight.w400, palette.mutedText),
      labelLarge: words(14, FontWeight.w700, palette.text),
    ),
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      primaryContainer: palette.surfaceAlt,
      onPrimaryContainer: palette.text,
      secondary: palette.warning,
      onSecondary: palette.warning,
      secondaryContainer: palette.surfaceAlt,
      onSecondaryContainer: palette.text,
      tertiary: palette.warning,
      onTertiary: palette.onPrimary,
      tertiaryContainer: palette.surfaceAlt,
      onTertiaryContainer: palette.success,
      error: palette.error,
      onError: palette.onPrimary,
      surface: palette.surface,
      onSurface: palette.text,
      onSurfaceVariant: palette.mutedText,
      surfaceContainerLowest: palette.surface,
      surfaceContainerLow: palette.surface,
      surfaceContainer: palette.surface,
      surfaceContainerHigh: palette.surface,
      surfaceContainerHighest: palette.surfaceAlt,
      outline: palette.success,
      outlineVariant: palette.border,
      surfaceTint: palette.success,
      inverseSurface: palette.text,
      onInverseSurface: palette.background,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: palette.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: LavkooType.fallback,
          fontWeight: FontWeight.w700,
          fontSize: Dimensions.fontSizeLarge,
          color: palette.text),
      systemOverlayStyle:
          isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LavkooShape.card),
        side: BorderSide(color: palette.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LavkooShape.card)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(LavkooShape.glass)),
      ),
      dragHandleColor: palette.border,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        side: BorderSide(color: palette.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      contentPadding: const EdgeInsets.all(Dimensions.paddingSize),
      hintStyle: TextStyle(
          color: palette.mutedText,
          fontFamily: family,
          fontFamilyFallback: LavkooType.fallback),
      labelStyle: TextStyle(color: palette.mutedText),
      border: LavkooShape.field(palette.border),
      enabledBorder: LavkooShape.field(palette.border),
      focusedBorder: LavkooShape.field(palette.primary, 1.6),
      errorBorder: LavkooShape.field(palette.error),
      focusedErrorBorder: LavkooShape.field(palette.error, 1.6),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.primary,
        side: BorderSide(color: palette.primary),
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.primary,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: palette.primary,
      foregroundColor: palette.onPrimary,
      elevation: 3,
      focusElevation: 3,
      extendedTextStyle: buttonText,
      shape: const StadiumBorder(),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.surface,
      selectedColor: palette.primary,
      side: BorderSide(color: palette.border),
      labelStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: LavkooType.fallback,
          fontSize: 13.5,
          color: WidgetStateColor.resolveWith((Set<WidgetState> states) =>
              states.contains(WidgetState.selected)
                  ? palette.onPrimary
                  : palette.text)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      checkmarkColor: palette.onPrimary,
      shape: const StadiumBorder(),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: palette.primary,
      unselectedLabelColor: palette.mutedText,
      indicatorColor: palette.accent,
      dividerColor: palette.border,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: _whenSelected(palette.primary, Colors.transparent),
      checkColor: WidgetStatePropertyAll<Color>(palette.onPrimary),
      side: BorderSide(color: palette.mutedText, width: 1.5),
    ),
    radioTheme: RadioThemeData(
        fillColor: _whenSelected(palette.primary, palette.mutedText)),
    switchTheme: SwitchThemeData(
      thumbColor: _whenSelected(palette.onPrimary, palette.mutedText),
      trackColor: _whenSelected(palette.primary, palette.surfaceAlt),
      trackOutlineColor: _whenSelected(palette.primary, palette.border),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.primary,
      linearTrackColor: palette.surfaceAlt,
    ),
    dividerTheme:
        DividerThemeData(color: palette.border, thickness: 1, space: 1),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: palette.primary,
      selectionColor: palette.accent.withValues(alpha: .35),
      selectionHandleColor: palette.primary,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        for (final TargetPlatform platform in TargetPlatform.values)
          platform: const LavkooPageTransitionsBuilder(),
      },
    ),
    extensions: <ThemeExtension<dynamic>>[
      isDark ? AppGlass.darkTokens : AppGlass.lightTokens,
    ],
  );
}

WidgetStateProperty<Color> _whenSelected(Color selected, Color otherwise) =>
    WidgetStateProperty.resolveWith((Set<WidgetState> states) =>
        states.contains(WidgetState.selected) ? selected : otherwise);
