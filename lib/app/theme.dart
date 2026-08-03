import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for Carely — "Calm Dusk": a quiet, evening palette so the
/// app feels like a settled room rather than a bright dashboard.
///
/// Prefer `context.palette` for any colour a widget needs, rather than
/// reaching for these constants or writing `context.isDark ? a : b` inline.
class AppColors {
  const AppColors._();

  // Dusk — the dark, flagship surface.
  static const Color duskBackground = Color(0xFF12151B);
  static const Color duskSurface = Color(0xFF1A1F27);
  static const Color duskSurfaceMuted = Color(0xFF222A35);
  static const Color duskBorder = Color(0xFF2C333F);
  static const Color duskHeading = Color(0xFFF3F0E9);
  static const Color duskBody = Color(0xFFD7DADE);
  static const Color duskMuted = Color(0xFF8B93A2);

  // Ivory — the light surface, same family, softened for daylight.
  static const Color ivoryBackground = Color(0xFFFBF8F2);
  static const Color ivorySurface = Color(0xFFFFFFFF);
  static const Color ivorySurfaceMuted = Color(0xFFF1ECE1);
  static const Color ivoryBorder = Color(0xFFE4DED0);
  static const Color ivoryHeading = Color(0xFF23271F);
  static const Color ivoryBody = Color(0xFF3B3F38);
  static const Color ivoryMuted = Color(0xFF767F73);

  // Accent — a quiet sage, one shade per surface for correct contrast.
  static const Color sageOnDusk = Color(0xFF9CC1AB);
  static const Color sageOnIvory = Color(0xFF4C7A63);

  static const Color danger = Color(0xFFCC6E52);
}

/// Resolved colours for the active brightness. Widgets read `context.palette`
/// instead of branching on `context.isDark` themselves.
class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.heading,
    required this.body,
    required this.muted,
    required this.accent,
    required this.onAccent,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color heading;
  final Color body;
  final Color muted;

  /// The single accent used for CTAs, icons and highlights.
  final Color accent;

  /// Text/icon colour to place on top of [accent].
  final Color onAccent;

  static const dusk = AppPalette(
    background: AppColors.duskBackground,
    surface: AppColors.duskSurface,
    surfaceMuted: AppColors.duskSurfaceMuted,
    border: AppColors.duskBorder,
    heading: AppColors.duskHeading,
    body: AppColors.duskBody,
    muted: AppColors.duskMuted,
    accent: AppColors.sageOnDusk,
    onAccent: AppColors.duskBackground,
  );

  static const ivory = AppPalette(
    background: AppColors.ivoryBackground,
    surface: AppColors.ivorySurface,
    surfaceMuted: AppColors.ivorySurfaceMuted,
    border: AppColors.ivoryBorder,
    heading: AppColors.ivoryHeading,
    body: AppColors.ivoryBody,
    muted: AppColors.ivoryMuted,
    accent: AppColors.sageOnIvory,
    onAccent: Colors.white,
  );
}

/// Spacing scale (4pt grid).
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double xxxl = 40;
  static const double xxxxl = 56;
}

/// Corner radii — restrained, so cards read as refined rather than bubbly.
class AppRadius {
  const AppRadius._();

  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;
}

/// Layout constants shared by every screen.
class AppLayout {
  const AppLayout._();

  /// Content never stretches past this, so the app stays readable on web and
  /// tablets instead of running edge to edge.
  static const double maxContentWidth = 560;

  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
}

class AppTheme {
  const AppTheme._();

  static TextTheme _textTheme(AppPalette palette) {
    final display = GoogleFonts.fraunces(
      color: palette.heading,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.6,
      height: 1.12,
    );

    return TextTheme(
      displaySmall: display.copyWith(fontSize: 36),
      headlineLarge: display.copyWith(fontSize: 30),
      headlineMedium: display.copyWith(fontSize: 26),
      headlineSmall: display.copyWith(fontSize: 22),
      titleLarge: GoogleFonts.inter(
        color: palette.heading,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: GoogleFonts.inter(
        color: palette.heading,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.inter(
        color: palette.body,
        fontSize: 16,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        color: palette.muted,
        fontSize: 14,
        height: 1.45,
      ),
      bodySmall: GoogleFonts.inter(
        color: palette.muted,
        fontSize: 12.5,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );
  }

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    final textTheme = _textTheme(palette);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.sageOnIvory,
          brightness: brightness,
        ).copyWith(
          surface: palette.background,
          onSurface: palette.body,
          primary: palette.accent,
          onPrimary: palette.onAccent,
          outline: palette.border,
          error: AppColors.danger,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.heading,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          disabledBackgroundColor: palette.muted.withValues(alpha: .18),
          disabledForegroundColor: palette.muted,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.heading,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(color: palette.muted),
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: palette.accent,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: palette.accent, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        side: BorderSide(color: palette.border),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: palette.heading,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.surfaceMuted,
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: palette.heading),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(color: palette.border),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.accent),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.background,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
    );
  }

  static final ThemeData lightTheme = _build(Brightness.light, AppPalette.ivory);
  static final ThemeData darkTheme = _build(Brightness.dark, AppPalette.dusk);
}

/// Convenience accessors so screens read `context.palette.heading` instead of
/// threading `Theme.of(context)` — and branching on brightness — everywhere.
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  AppPalette get palette => isDark ? AppPalette.dusk : AppPalette.ivory;

  /// True on phone-width layouts.
  bool get isCompact => MediaQuery.sizeOf(this).width < 600;
}
