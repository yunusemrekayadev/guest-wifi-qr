import 'package:flutter/material.dart';

/// Brand colors shared by the light and dark themes.
abstract final class WifiBrand {
  static const seed = Color(0xff2563eb);
  static const blue = Color(0xff2563eb);
  static const cyan = Color(0xff06b6d4);
  static const deepBlue = Color(0xff1e3a8a);
  static const deepTeal = Color(0xff155e75);

  /// The brand gradient used by the logo and the hero banner.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [blue, cyan],
  );
}

/// Semantic colors that Material's [ColorScheme] does not cover.
@immutable
class WifiPalette extends ThemeExtension<WifiPalette> {
  const WifiPalette({
    required this.success,
    required this.successContainer,
    required this.danger,
    required this.dangerContainer,
    required this.heroGradient,
    required this.onHero,
  });

  final Color success;
  final Color successContainer;
  final Color danger;
  final Color dangerContainer;
  final Gradient heroGradient;
  final Color onHero;

  static const light = WifiPalette(
    success: Color(0xff15803d),
    successContainer: Color(0xffdcfce7),
    danger: Color(0xffb91c1c),
    dangerContainer: Color(0xfffee2e2),
    heroGradient: WifiBrand.gradient,
    onHero: Colors.white,
  );

  static const dark = WifiPalette(
    success: Color(0xff4ade80),
    successContainer: Color(0xff12301f),
    danger: Color(0xfff87171),
    dangerContainer: Color(0xff3b1517),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [WifiBrand.deepBlue, WifiBrand.deepTeal],
    ),
    onHero: Colors.white,
  );

  static WifiPalette of(BuildContext context) =>
      Theme.of(context).extension<WifiPalette>() ?? light;

  @override
  WifiPalette copyWith({
    Color? success,
    Color? successContainer,
    Color? danger,
    Color? dangerContainer,
    Gradient? heroGradient,
    Color? onHero,
  }) => WifiPalette(
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    danger: danger ?? this.danger,
    dangerContainer: dangerContainer ?? this.dangerContainer,
    heroGradient: heroGradient ?? this.heroGradient,
    onHero: onHero ?? this.onHero,
  );

  @override
  WifiPalette lerp(WifiPalette? other, double t) {
    if (other == null) return this;
    return WifiPalette(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      heroGradient: Gradient.lerp(heroGradient, other.heroGradient, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
    );
  }
}

ThemeData wifiTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    brightness: brightness,
    seedColor: WifiBrand.seed,
    dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
  );
  final colorScheme = base.copyWith(
    primary: dark ? const Color(0xff93c5fd) : WifiBrand.blue,
    onPrimary: dark ? const Color(0xff0b1f4d) : Colors.white,
    primaryContainer: dark ? const Color(0xff1e335f) : const Color(0xffdbeafe),
    onPrimaryContainer: dark
        ? const Color(0xffdbeafe)
        : const Color(0xff172554),
    secondary: dark ? const Color(0xff67e8f9) : const Color(0xff0e7490),
    secondaryContainer: dark
        ? const Color(0xff123a46)
        : const Color(0xffcffafe),
    onSecondaryContainer: dark
        ? const Color(0xffcffafe)
        : const Color(0xff083344),
    surface: dark ? const Color(0xff0a0f1c) : const Color(0xfff5f7fb),
    onSurface: dark ? const Color(0xffe5e9f3) : const Color(0xff0f172a),
    onSurfaceVariant: dark ? const Color(0xff97a3ba) : const Color(0xff556072),
    surfaceContainerLowest: dark ? const Color(0xff070b15) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xff111827) : Colors.white,
    surfaceContainer: dark ? const Color(0xff161e2f) : const Color(0xffeef2f8),
    surfaceContainerHigh: dark
        ? const Color(0xff1c2538)
        : const Color(0xffe7ecf4),
    surfaceContainerHighest: dark
        ? const Color(0xff243046)
        : const Color(0xffe0e6f0),
    outline: dark ? const Color(0xff46526a) : const Color(0xffc3cad7),
    outlineVariant: dark ? const Color(0xff233047) : const Color(0xffe2e7f0),
  );

  final radius = BorderRadius.circular(16);
  final typography = Typography.material2021();
  final baseText = typography.englishLike
      .merge(dark ? typography.white : typography.black)
      .apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      );
  final textTheme = baseText.copyWith(
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    headlineSmall: baseText.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
    titleLarge: baseText.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
    ),
    titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: baseText.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
  );

  const buttonSize = Size(64, 52);
  final buttonShape = RoundedRectangleBorder(borderRadius: radius);
  final inverseSurface = dark
      ? colorScheme.surfaceContainerHighest
      : const Color(0xff1c2433);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: colorScheme.surface,
    extensions: [dark ? WifiPalette.dark : WifiPalette.light],
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colorScheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark
          ? colorScheme.surfaceContainerHigh
          : colorScheme.surfaceContainer.withValues(alpha: 0.6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      prefixIconColor: colorScheme.onSurfaceVariant,
      suffixIconColor: colorScheme.onSurfaceVariant,
      errorMaxLines: 3,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.error, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 22),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        side: BorderSide(color: colorScheme.outline),
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      labelStyle: textTheme.labelLarge?.copyWith(fontSize: 14),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      side: BorderSide(color: colorScheme.outlineVariant),
      backgroundColor: colorScheme.surfaceContainer,
      selectedColor: colorScheme.primary,
      secondarySelectedColor: colorScheme.primary,
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(
        fontSize: 14,
        color: colorScheme.onPrimary,
      ),
      iconTheme: IconThemeData(size: 18, color: colorScheme.onSurfaceVariant),
      shape: const StadiumBorder(),
    ),
    switchTheme: SwitchThemeData(
      thumbIcon: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const Icon(Icons.check_rounded)
            : null,
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: radius),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      titleTextStyle: textTheme.titleSmall?.copyWith(
        color: colorScheme.onSurface,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: textTheme.titleLarge,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(8),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: inverseSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: textTheme.bodySmall?.copyWith(
        color: dark ? colorScheme.onSurface : Colors.white,
      ),
    ),
  );
}
