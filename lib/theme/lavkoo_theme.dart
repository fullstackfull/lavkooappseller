import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_press_light.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The look of the app, by day or by night, in the letters of the language being read.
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
  final LavkooLight light = LavkooLight.inBrightness(brightness);
  final bool isDark = brightness == Brightness.dark;
  final String family =
      languageCode == 'ar' ? LavkooType.arabic : LavkooType.latin;
  final RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LavkooShape.button));
  const Size buttonSize = Size(64, LavkooShape.touch);
  final Color lampFlat = light.lamp[1];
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
    splashColor: light.flash,
    splashFactory: const LavkooPressLight(),
    // The page's own colour is painted once, behind the whole app, by LavkooGroundWidget.
    scaffoldBackgroundColor: Colors.transparent,
    iconTheme: IconThemeData(color: palette.text),
    textTheme: TextTheme(
      headlineLarge: words(24, FontWeight.w800, palette.mutedText),
      headlineMedium: words(20, FontWeight.w800, palette.mutedText),
      titleLarge: words(20, FontWeight.w800, palette.text),
      titleMedium: words(16, FontWeight.w500, palette.text),
      titleSmall: words(14, FontWeight.w500, palette.text),
      bodyLarge: words(16, FontWeight.w400, palette.text),
      bodyMedium: words(14, FontWeight.w400, palette.text),
      bodySmall: words(12.5, FontWeight.w400, palette.mutedText),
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
          fontWeight: FontWeight.w800,
          fontSize: 19,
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
      backgroundColor: palette.surfaceOver,
      surfaceTintColor: Colors.transparent,
      barrierColor: light.veil,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LavkooShape.stage)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: light.sheet.last,
      modalBarrierColor: light.veil,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(LavkooShape.stage)),
      ),
      dragHandleColor: palette.strongBorder,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.surfaceOver,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        side: BorderSide(color: palette.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surfaceOver,
      contentPadding: const EdgeInsets.all(Dimensions.paddingSize),
      hintStyle: TextStyle(
          color: palette.mutedText,
          fontFamily: family,
          fontFamilyFallback: LavkooType.fallback),
      labelStyle: TextStyle(color: palette.mutedText),
      floatingLabelStyle:
          LavkooType.nameOnTheEdge.copyWith(color: palette.mutedText),
      border: LavkooShape.field(palette.strongBorder),
      enabledBorder: LavkooShape.field(palette.strongBorder),
      focusedBorder: LavkooShape.field(palette.accent, 1.6),
      errorBorder: LavkooShape.field(palette.error),
      focusedErrorBorder: LavkooShape.field(palette.error, 1.6),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: lampFlat,
        foregroundColor: light.onLamp,
        disabledBackgroundColor: palette.fill,
        disabledForegroundColor: palette.mutedText,
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
        backgroundBuilder: (_, __, Widget? child) => _LampFace(
            light: light, colour: lampFlat, child: child ?? const SizedBox()),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: lampFlat,
        foregroundColor: light.onLamp,
        disabledBackgroundColor: palette.fill,
        disabledForegroundColor: palette.mutedText,
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
        backgroundBuilder: (_, __, Widget? child) => _LampFace(
            light: light, colour: lampFlat, child: child ?? const SizedBox()),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.text,
        side: BorderSide(color: palette.strongBorder),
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
      backgroundColor: lampFlat,
      foregroundColor: light.onLamp,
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
    badgeTheme: BadgeThemeData(
      backgroundColor: palette.badge,
      textColor: palette.onBadge,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: palette.text,
      unselectedLabelColor: palette.mutedText,
      indicatorColor: palette.accent,
      dividerColor: palette.border,
      labelStyle: buttonText,
      unselectedLabelStyle: buttonText,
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
      trackColor: _whenSelected(palette.successMark, palette.surfaceAlt),
      trackOutlineColor:
          _whenSelected(palette.successMark, palette.strongBorder),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.accent,
      linearTrackColor: palette.surfaceAlt,
      strokeCap: StrokeCap.round,
      borderRadius: BorderRadius.circular(LavkooShape.button),
    ),
    dividerTheme:
        DividerThemeData(color: palette.border, thickness: 1, space: 1),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: palette.accent,
      selectionColor: palette.accent.withValues(alpha: .35),
      selectionHandleColor: palette.accent,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        for (final TargetPlatform platform in TargetPlatform.values)
          platform: const LavkooPageTransitionsBuilder(),
      },
    ),
  );
}

WidgetStateProperty<Color> _whenSelected(Color selected, Color otherwise) =>
    WidgetStateProperty.resolveWith((Set<WidgetState> states) =>
        states.contains(WidgetState.selected) ? selected : otherwise);

/// The lamplight on the face of a main button. A button given a colour of its own keeps it: only one
/// that wears the lamp's is lit.
class _LampFace extends StatelessWidget {
  const _LampFace(
      {required this.light, required this.colour, required this.child});

  final LavkooLight light;
  final Color colour;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Material? button = context.findAncestorWidgetOfExactType<Material>();
    if (button?.color != colour) return child;
    final ShapeBorder? shape = button?.shape;

    return Ink(
      decoration: ShapeDecoration(
        gradient: light.lampGradient,
        shape: (shape is OutlinedBorder ? shape : const StadiumBorder())
            .copyWith(side: BorderSide(color: light.lampEdge)),
      ),
      child: child,
    );
  }
}
