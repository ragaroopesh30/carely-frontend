import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for Carely.
///
/// Every colour, radius and spacing value used in the app comes from here so
/// screens stay in sync. Prefer `context.colors` / `Theme.of(context)` over
/// reaching for these constants directly inside widgets.
class AppColors {
  const AppColors._();

  // Brand
  static const Color primary = Color(0xFF6C9E82);
  static const Color deepGreen = Color(0xFF294B3A);
  static const Color deepGreenSoft = Color(0xFF3D7056);

  // Light surfaces
  static const Color cream = Color(0xFFF8F5F0);
  static const Color creamTint = Color(0xFFF2F7F1);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFEAF1EB);
  static const Color surfaceAccent = Color(0xFFE3EEE6);

  // Light text
  static const Color ink = Color(0xFF222222);
  static const Color inkMuted = Color(0xFF637067);
  static const Color inkFaint = Color(0xFF829087);

  // Light lines
  static const Color border = Color(0xFFD6DED6);
  static const Color borderSoft = Color(0xFFE6E5DF);

  // On dark green surfaces
  static const Color onGreenBright = Color(0xFFDDEBE0);
  static const Color onGreenMuted = Color(0xFFB9D5C2);
  static const Color pulse = Color(0xFFA9D4B3);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF13201A);
  static const Color darkSurface = Color(0xFF1B2C23);
  static const Color darkSurfaceMuted = Color(0xFF24382C);
  static const Color darkBorder = Color(0xFF2F4436);

  // Feedback
  static const Color danger = Color(0xFFB3452F);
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
}

/// Corner radii.
class AppRadius {
  const AppRadius._();

  static const double sm = 12;
  static const double md = 18;
  static const double lg = 22;
  static const double xl = 26;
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

  // Kept for backwards compatibility with existing screens.
  static const Color primary = AppColors.primary;
  static const Color deepGreen = AppColors.deepGreen;
  static const Color background = AppColors.cream;
  static const Color text = AppColors.ink;

  static TextTheme _textTheme(Color heading, Color body, Color muted) {
    final display = GoogleFonts.fraunces(
      color: heading,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.1,
    );

    return TextTheme(
      displaySmall: display.copyWith(fontSize: 38),
      headlineLarge: display.copyWith(fontSize: 32),
      headlineMedium: display.copyWith(fontSize: 28),
      headlineSmall: display.copyWith(fontSize: 24),
      titleLarge: GoogleFonts.inter(
        color: heading,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: GoogleFonts.inter(
        color: heading,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.inter(color: body, fontSize: 16, height: 1.5),
      bodyMedium: GoogleFonts.inter(color: muted, fontSize: 14, height: 1.45),
      bodySmall: GoogleFonts.inter(color: muted, fontSize: 12.5, height: 1.4),
      labelLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );
  }

  static ThemeData _base(ColorScheme scheme, TextTheme textTheme) {
    final isLight = scheme.brightness == Brightness.light;
    final outline = isLight ? AppColors.border : Colors.white24;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isLight ? AppColors.deepGreen : AppColors.primary,
          foregroundColor: isLight ? Colors.white : AppColors.darkBackground,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: .12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: .38),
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
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight
            ? AppColors.surface
            : AppColors.darkSurface.withValues(alpha: .8),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: isLight ? AppColors.inkFaint : Colors.white38,
        ),
        labelStyle: textTheme.bodyMedium,
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isLight ? AppColors.borderSoft : Colors.white12,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        side: BorderSide(color: outline),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight ? AppColors.deepGreen : AppColors.darkSurface,
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isLight ? AppColors.cream : AppColors.darkSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
    );
  }

  static final ThemeData lightTheme = _base(
    ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      outline: AppColors.border,
      error: AppColors.danger,
    ),
    _textTheme(AppColors.deepGreen, AppColors.ink, AppColors.inkMuted),
  );

  static final ThemeData darkTheme = _base(
    ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      surface: AppColors.darkBackground,
      onSurface: const Color(0xFFE7EFE9),
      primary: AppColors.primary,
      outline: Colors.white24,
    ),
    _textTheme(
      const Color(0xFFE7EFE9),
      const Color(0xFFE7EFE9),
      const Color(0xFF9DB0A3),
    ),
  );
}

/// Convenience accessors so screens read `context.colors.primary` instead of
/// threading `Theme.of(context)` through every widget.
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// True on phone-width layouts.
  bool get isCompact => MediaQuery.sizeOf(this).width < 600;
}
