import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for Carely — indigo, violet and teal on a paper/ink ground.
/// Both light ("Ivory") and dark ("Dusk") are first-class; the app follows
/// the device's theme rather than forcing one.
///
/// Prefer `context.palette` for any colour a widget needs, rather than
/// reaching for these constants or writing `context.isDark ? a : b` inline.
class AppColors {
  const AppColors._();

  // Dusk — dark surface.
  static const Color duskBackground = Color(0xFF100F1B);
  static const Color duskSurface = Color(0xFF1A1830);
  static const Color duskSurfaceMuted = Color(0xFF0B0A14);
  static const Color duskBorder = Color(0xFF2C2A44);
  static const Color duskHeading = Color(0xFFF1EFFB);
  static const Color duskBody = Color(0xFFB9B6D1);
  static const Color duskMuted = Color(0xFF726F8C);

  // Ivory — light surface, same family, softened for daylight.
  static const Color ivoryBackground = Color(0xFFFAF8FC);
  static const Color ivorySurface = Color(0xFFFFFFFF);
  static const Color ivorySurfaceMuted = Color(0xFFF1EEF7);
  static const Color ivoryBorder = Color(0xFFE4E1EE);
  static const Color ivoryHeading = Color(0xFF171625);
  static const Color ivoryBody = Color(0xFF4D4B63);
  static const Color ivoryMuted = Color(0xFF8B89A0);

  // Brand hues — one shade per surface for correct contrast.
  static const Color indigoOnDusk = Color(0xFF8892EE);
  static const Color violetOnDusk = Color(0xFFBBA6F7);
  static const Color tealOnDusk = Color(0xFF5BCFC6);

  static const Color indigoOnIvory = Color(0xFF4A55C4);
  static const Color violetOnIvory = Color(0xFF8D6FE0);
  static const Color tealOnIvory = Color(0xFF268F88);

  static const Color danger = Color(0xFFBD5B52);
  static const Color success = Color(0xFF2E8F63);

  static const Color warningOnDusk = Color(0xFFE0B564);
  static const Color warningOnIvory = Color(0xFFB5872E);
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
    required this.indigo,
    required this.violet,
    required this.teal,
    required this.warning,
    required this.onAccent,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color heading;
  final Color body;
  final Color muted;

  /// The three brand hues. `indigo` is the default single accent (links,
  /// focus rings, most icons); `violet` and `teal` colour specific moments
  /// — sentiment/relationship warmth and growth/progress, respectively —
  /// rather than being decoration.
  final Color indigo;
  final Color violet;
  final Color teal;

  /// State colour only — a gentle amber, never used as a brand accent.
  /// Reserved for things like an "anxious" mood badge, never for CTAs.
  final Color warning;

  /// Text/icon colour to place on top of a brand fill or gradient.
  final Color onAccent;

  /// Back-compat single accent — the default brand colour.
  Color get accent => indigo;

  /// The signature indigo → violet → teal gradient used on primary CTAs,
  /// the hero check-in card, user chat bubbles, and the brand mark.
  List<Color> get brandGradient => [indigo, violet, teal];

  static const dusk = AppPalette(
    background: AppColors.duskBackground,
    surface: AppColors.duskSurface,
    surfaceMuted: AppColors.duskSurfaceMuted,
    border: AppColors.duskBorder,
    heading: AppColors.duskHeading,
    body: AppColors.duskBody,
    muted: AppColors.duskMuted,
    indigo: AppColors.indigoOnDusk,
    violet: AppColors.violetOnDusk,
    teal: AppColors.tealOnDusk,
    warning: AppColors.warningOnDusk,
    onAccent: Colors.white,
  );

  static const ivory = AppPalette(
    background: AppColors.ivoryBackground,
    surface: AppColors.ivorySurface,
    surfaceMuted: AppColors.ivorySurfaceMuted,
    border: AppColors.ivoryBorder,
    heading: AppColors.ivoryHeading,
    body: AppColors.ivoryBody,
    muted: AppColors.ivoryMuted,
    indigo: AppColors.indigoOnIvory,
    violet: AppColors.violetOnIvory,
    teal: AppColors.tealOnIvory,
    warning: AppColors.warningOnIvory,
    onAccent: Colors.white,
  );
}

/// Spacing scale (8pt grid).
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

/// Corner radii — generous, so cards read as soft and premium rather than
/// clipped Material defaults.
class AppRadius {
  const AppRadius._();

  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 30;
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
          seedColor: AppColors.indigoOnIvory,
          brightness: brightness,
        ).copyWith(
          surface: palette.background,
          onSurface: palette.body,
          primary: palette.indigo,
          onPrimary: palette.onAccent,
          secondary: palette.violet,
          tertiary: palette.teal,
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
          backgroundColor: palette.indigo,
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
          color: palette.indigo,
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
          borderSide: BorderSide(color: palette.indigo, width: 1.4),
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
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.indigo),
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

  static final ThemeData lightTheme = _build(
    Brightness.light,
    AppPalette.ivory,
  );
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
