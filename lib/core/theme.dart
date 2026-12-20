import 'package:flutter/material.dart';

const double aweMinWidth = 380;
const double aweMinHeight = 600;

/// 界面配色。通过 `context.awe` 取用，亮/暗主题各一份。
@immutable
class AweColors extends ThemeExtension<AweColors> {
  const AweColors({
    required this.ink,
    required this.muted,
    required this.paper,
    required this.hairline,
    required this.surface,
    required this.surfaceAlt,
    required this.onInk,
    required this.hint,
    required this.glassBorder,
    required this.shadow,
    required this.gradientStart,
    required this.gradientEnd,
    required this.orbCool,
    required this.orbWarm,
    required this.accent,
    required this.green,
  });

  final Color ink;
  final Color muted;
  final Color paper;
  final Color hairline;
  final Color surface;
  final Color surfaceAlt;
  final Color onInk;
  final Color hint;
  final Color glassBorder;
  final Color shadow;
  final Color gradientStart;
  final Color gradientEnd;
  final Color orbCool;
  final Color orbWarm;
  final Color accent;
  final Color green;

  static const AweColors light = AweColors(
    ink: Color(0xFF141414),
    muted: Color(0xFF71716C),
    paper: Color(0xFFF6F6F3),
    hairline: Color(0xFFE4E4DF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF0F0EC),
    onInk: Color(0xFFFFFFFF),
    hint: Color(0xFF9B9B96),
    glassBorder: Color(0xEBFFFFFF),
    shadow: Color(0xFF141414),
    gradientStart: Color(0xFFFAFAF8),
    gradientEnd: Color(0xFFF0F0EC),
    orbCool: Color(0xFFDDE4DE),
    orbWarm: Color(0xFFF0E5DF),
    accent: Color(0xFFE5484D),
    green: Color(0xFF2E9E62),
  );

  static const AweColors dark = AweColors(
    ink: Color(0xFFEDEDE8),
    muted: Color(0xFF9A9A94),
    paper: Color(0xFF141413),
    hairline: Color(0xFF33332F),
    surface: Color(0xFF232321),
    surfaceAlt: Color(0xFF2C2C29),
    onInk: Color(0xFF141413),
    hint: Color(0xFF75756F),
    glassBorder: Color(0x14FFFFFF),
    shadow: Color(0xFF000000),
    gradientStart: Color(0xFF181817),
    gradientEnd: Color(0xFF0D0D0C),
    orbCool: Color(0xFF1F2B25),
    orbWarm: Color(0xFF2B211B),
    accent: Color(0xFFFF6369),
    green: Color(0xFF43BF7D),
  );

  bool get isDark =>
      ThemeData.estimateBrightnessForColor(paper) == Brightness.dark;

  TextStyle get micro => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        color: muted,
      );

  TextStyle get caption => TextStyle(
        fontSize: 11,
        height: 1.45,
        color: muted,
      );

  /// 让品牌色在暗色背景上保持可读。
  Color brand(Color color) =>
      isDark ? Color.lerp(color, ink, 0.35)! : color;

  @override
  AweColors copyWith({
    Color? ink,
    Color? muted,
    Color? paper,
    Color? hairline,
    Color? surface,
    Color? surfaceAlt,
    Color? onInk,
    Color? hint,
    Color? glassBorder,
    Color? shadow,
    Color? gradientStart,
    Color? gradientEnd,
    Color? orbCool,
    Color? orbWarm,
    Color? accent,
    Color? green,
  }) {
    return AweColors(
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      paper: paper ?? this.paper,
      hairline: hairline ?? this.hairline,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      onInk: onInk ?? this.onInk,
      hint: hint ?? this.hint,
      glassBorder: glassBorder ?? this.glassBorder,
      shadow: shadow ?? this.shadow,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      orbCool: orbCool ?? this.orbCool,
      orbWarm: orbWarm ?? this.orbWarm,
      accent: accent ?? this.accent,
      green: green ?? this.green,
    );
  }

  @override
  AweColors lerp(ThemeExtension<AweColors>? other, double t) {
    if (other is! AweColors) return this;
    return AweColors(
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      onInk: Color.lerp(onInk, other.onInk, t)!,
      hint: Color.lerp(hint, other.hint, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      gradientStart: Color.lerp(gradientStart, other.gradientStart, t)!,
      gradientEnd: Color.lerp(gradientEnd, other.gradientEnd, t)!,
      orbCool: Color.lerp(orbCool, other.orbCool, t)!,
      orbWarm: Color.lerp(orbWarm, other.orbWarm, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      green: Color.lerp(green, other.green, t)!,
    );
  }
}

extension AweColorsOf on BuildContext {
  AweColors get awe => Theme.of(this).extension<AweColors>() ?? AweColors.light;
}

ThemeData buildAweTheme({bool dark = false}) {
  final colors = dark ? AweColors.dark : AweColors.light;

  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: 'Helvetica Neue',
    scaffoldBackgroundColor: colors.paper,
    extensions: <ThemeExtension<dynamic>>[colors],
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.ink,
      brightness: dark ? Brightness.dark : Brightness.light,
      surface: colors.surface,
      onSurface: colors.ink,
      error: colors.accent,
    ),
    textTheme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light)
        .textTheme
        .copyWith(
          bodyMedium: TextStyle(color: colors.ink, fontSize: 14),
          titleLarge: TextStyle(
            color: colors.ink,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
    inputDecorationTheme: InputDecorationTheme(
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      hintStyle: TextStyle(color: colors.hint, fontSize: 14),
    ),
  );
}
