import 'package:flutter/material.dart';

/// DigiMag's "Newsprint and Vermilion" palette: warm paper, deep ink and a
/// single red accent, like the masthead of a printed weekly. Dark mode
/// keeps the same roles on a charcoal page with a softer red.
class AppColors {
  AppColors._();

  // Light
  static const paper = Color(0xFFF7F3EC);
  static const paperRaised = Color(0xFFFFFDF8);
  static const paperSunken = Color(0xFFEFE8DC);
  static const ink = Color(0xFF17181C);
  static const inkMuted = Color(0xFF66625B);
  static const rule = Color(0xFFE2DACB);
  static const vermilion = Color(0xFFD62D20);
  static const vermilionDeep = Color(0xFFA8201A);
  static const slate = Color(0xFF1F4E5F);

  // Dark
  static const night = Color(0xFF111315);
  static const nightRaised = Color(0xFF1A1D21);
  static const nightSunken = Color(0xFF23272C);
  static const chalk = Color(0xFFEFE9DE);
  static const chalkMuted = Color(0xFFA6A097);
  static const nightRule = Color(0xFF2F3338);
  static const ember = Color(0xFFFF5D4F);
  static const mist = Color(0xFF8CC3D4);
}

/// Font families bundled in assets/fonts.
class AppFonts {
  AppFonts._();

  static const masthead = 'Gloock';
  static const serif = 'Lora';
  static const sans = 'WorkSans';
}

/// Extra colours the Material scheme has no slot for.
@immutable
class NewsPalette extends ThemeExtension<NewsPalette> {
  const NewsPalette({
    required this.accent,
    required this.muted,
    required this.rule,
    required this.sunken,
  });

  final Color accent;
  final Color muted;
  final Color rule;
  final Color sunken;

  static const light = NewsPalette(
    accent: AppColors.vermilion,
    muted: AppColors.inkMuted,
    rule: AppColors.rule,
    sunken: AppColors.paperSunken,
  );

  static const dark = NewsPalette(
    accent: AppColors.ember,
    muted: AppColors.chalkMuted,
    rule: AppColors.nightRule,
    sunken: AppColors.nightSunken,
  );

  static NewsPalette of(BuildContext context) =>
      Theme.of(context).extension<NewsPalette>() ?? light;

  @override
  NewsPalette copyWith({
    Color? accent,
    Color? muted,
    Color? rule,
    Color? sunken,
  }) =>
      NewsPalette(
        accent: accent ?? this.accent,
        muted: muted ?? this.muted,
        rule: rule ?? this.rule,
        sunken: sunken ?? this.sunken,
      );

  @override
  NewsPalette lerp(NewsPalette? other, double t) {
    if (other == null) return this;
    return NewsPalette(
      accent: Color.lerp(accent, other.accent, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      sunken: Color.lerp(sunken, other.sunken, t)!,
    );
  }
}

class MyTheme {
  MyTheme._();

  static ThemeData lightTheme([BuildContext? context]) => _build(
        scheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.vermilion,
          onPrimary: Colors.white,
          primaryContainer: Color(0xFFFFDAD4),
          onPrimaryContainer: AppColors.vermilionDeep,
          secondary: AppColors.slate,
          onSecondary: Colors.white,
          secondaryContainer: Color(0xFFD5E6EC),
          onSecondaryContainer: AppColors.slate,
          tertiary: AppColors.ink,
          onTertiary: AppColors.paper,
          error: Color(0xFFB3261E),
          onError: Colors.white,
          surface: AppColors.paper,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.inkMuted,
          surfaceContainerLowest: AppColors.paperRaised,
          surfaceContainerLow: AppColors.paperRaised,
          surfaceContainer: AppColors.paperRaised,
          surfaceContainerHigh: AppColors.paperSunken,
          surfaceContainerHighest: AppColors.paperSunken,
          outline: Color(0xFFB9B0A0),
          outlineVariant: AppColors.rule,
          inverseSurface: AppColors.ink,
          onInverseSurface: AppColors.paper,
        ),
        palette: NewsPalette.light,
      );

  static ThemeData darkTheme([BuildContext? context]) => _build(
        scheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.ember,
          onPrimary: Color(0xFF2B0603),
          primaryContainer: Color(0xFF5C1510),
          onPrimaryContainer: Color(0xFFFFDAD4),
          secondary: AppColors.mist,
          onSecondary: Color(0xFF07242D),
          secondaryContainer: Color(0xFF1E3B45),
          onSecondaryContainer: Color(0xFFCDE8F0),
          tertiary: AppColors.chalk,
          onTertiary: AppColors.night,
          error: Color(0xFFFFB4AB),
          onError: Color(0xFF690005),
          surface: AppColors.night,
          onSurface: AppColors.chalk,
          onSurfaceVariant: AppColors.chalkMuted,
          surfaceContainerLowest: AppColors.night,
          surfaceContainerLow: AppColors.nightRaised,
          surfaceContainer: AppColors.nightRaised,
          surfaceContainerHigh: AppColors.nightSunken,
          surfaceContainerHighest: AppColors.nightSunken,
          outline: Color(0xFF5A5F66),
          outlineVariant: AppColors.nightRule,
          inverseSurface: AppColors.chalk,
          onInverseSurface: AppColors.night,
        ),
        palette: NewsPalette.dark,
      );

  static ThemeData _build({
    required ColorScheme scheme,
    required NewsPalette palette,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: AppFonts.sans,
    );
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    TextStyle? serif(TextStyle? style, double height) => style?.copyWith(
        fontFamily: AppFonts.serif,
        fontWeight: FontWeight.w700,
        height: height);
    final textTheme = text.copyWith(
      displaySmall: serif(text.displaySmall, 1.15),
      headlineMedium: serif(text.headlineMedium, 1.2),
      headlineSmall: serif(text.headlineSmall, 1.22),
      titleLarge: serif(text.titleLarge, 1.25),
      titleMedium: serif(text.titleMedium, 1.3),
      bodyLarge: text.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
      labelSmall: text.labelSmall
          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2),
    );

    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: palette.rule),
    );
    WidgetStateProperty<T> selected<T>(T on, T off) =>
        WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? on : off);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: [palette],
      dividerTheme:
          DividerThemeData(color: palette.rule, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.rule),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        height: 68,
        labelTextStyle: selected(
          TextStyle(
              fontFamily: AppFonts.sans,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: scheme.primary),
          TextStyle(
              fontFamily: AppFonts.sans,
              fontSize: 12,
              color: scheme.onSurfaceVariant),
        ),
        iconTheme: selected(
          IconThemeData(color: scheme.primary),
          IconThemeData(color: scheme.onSurfaceVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
            borderSide: BorderSide(color: scheme.primary, width: 1.6)),
        errorBorder:
            fieldBorder.copyWith(borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder: fieldBorder.copyWith(
            borderSide: BorderSide(color: scheme.error, width: 1.6)),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontFamily: AppFonts.sans,
              fontWeight: FontWeight.w700,
              fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(
              fontFamily: AppFonts.sans,
              fontWeight: FontWeight.w700,
              fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(
              fontFamily: AppFonts.sans, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.onSurface,
        side: BorderSide(color: palette.rule),
        labelStyle: TextStyle(
            fontFamily: AppFonts.sans, color: scheme.onSurface, fontSize: 14),
        secondaryLabelStyle:
            TextStyle(fontFamily: AppFonts.sans, color: scheme.surface),
        checkmarkColor: scheme.surface,
        shape: const StadiumBorder(),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
            fontFamily: AppFonts.sans, color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: TextStyle(
            fontFamily: AppFonts.sans, fontSize: 16, color: scheme.onSurface),
      ),
    );
  }
}
