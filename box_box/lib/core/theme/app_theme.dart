// =============================================================================
// BOX BOX — Stitch Design System Theme
// =============================================================================
// Sharp 0px motorsport telemetry aesthetic:
//   Surface: #0B0B0D | Card: #171719 | High: #222226
//   Primary: #E10600 | Secondary: #FFD600 | Outline: #313032
//   Display: Bebas Neue | Body: Montserrat | Telemetry: Space Mono
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// =============================================================================
// COLOR PALETTE
// =============================================================================

class AppColors {
  AppColors._();

  // --- Stitch Surface Hierarchy ---
  static const Color backgroundPrimary = Color(0xFF0B0B0D); // deep-black
  static const Color backgroundSecondary = Color(0xFF0F0F12);
  static const Color backgroundCard = Color(0xFF171719); // surface-container
  static const Color backgroundElevated = Color(0xFF222226); // surface-container-high

  // --- Brand / Accent ---
  static const Color f1Red = Color(0xFFE10600); // racing-red (primary)
  static const Color f1RedDark = Color(0xFFB50500);
  static const Color f1RedLight = Color(0xFFFF3119);
  static const Color racingGold = Color(0xFFFFD600); // warm-yellow (secondary)
  static const Color racingSilver = Color(0xFFC0C0C0);
  static const Color racingBronze = Color(0xFFCD7F32);
  static const Color tealAccent = Color(0xFF00D26A); // success green

  // --- Text ---
  static const Color textPrimary = Color(0xFFF4F2ED); // off-white
  static const Color textSecondary = Color(0xFF999999); // muted-grey
  static const Color textTertiary = Color(0xFF6B6B70);
  static const Color textOnRed = Color(0xFFFFFFFF);

  // --- Dividers & Hard Structural Borders ---
  static const Color divider = Color(0xFF262528); // outline-variant
  static const Color border = Color(0xFF313032); // outline
  static const Color borderHighlight = Color(0xFF454448);

  // --- Status ---
  static const Color live = Color(0xFFE10600);
  static const Color upcoming = Color(0xFFFFD600);
  static const Color completed = Color(0xFF6B6B70);
  static const Color safetyCarYellow = Color(0xFFFFD600);
  static const Color greenFlag = Color(0xFF00D26A);
  static const Color redFlag = Color(0xFFFF4D4D);

  // --- Team Colors ---
  static const Color redBull = Color(0xFF3671C6);
  static const Color ferrari = Color(0xFFE10600);
  static const Color mercedes = Color(0xFF27F4D2);
  static const Color mclaren = Color(0xFFFF8000);
  static const Color astonMartin = Color(0xFF358C75);
  static const Color alpine = Color(0xFF0093CC);
  static const Color haas = Color(0xFFB6BABD);
  static const Color williams = Color(0xFF64C4FF);
  static const Color kickSauber = Color(0xFF52E252);
  static const Color racingBulls = Color(0xFF6692FF);

  // --- Gradients ---
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A0A0C), Color(0xFF141416), Color(0xFF0B0B0D)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF171719), Color(0xFF0B0B0D)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E1E22), Color(0xFF171719)],
  );

  static const LinearGradient redAccentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFE10600), Color(0xFFB50500)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD600), Color(0xFFFFA800)],
  );
}

// =============================================================================
// TYPOGRAPHY (Bebas Neue + Montserrat + Space Mono)
// =============================================================================

class AppTypography {
  AppTypography._();

  // Display / Headlines — Bebas Neue
  static TextStyle get displayLarge => GoogleFonts.bebasNeue(
    fontSize: 44,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    letterSpacing: 1.0,
    height: 0.98,
  );

  static TextStyle get displayMedium => GoogleFonts.bebasNeue(
    fontSize: 32,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    letterSpacing: 0.8,
    height: 1.0,
  );

  static TextStyle get headlineLarge => GoogleFonts.bebasNeue(
    fontSize: 28,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    letterSpacing: 0.7,
    height: 1.02,
  );

  static TextStyle get headlineMedium => GoogleFonts.bebasNeue(
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    letterSpacing: 0.6,
    height: 1.05,
  );

  static TextStyle get headlineSmall => GoogleFonts.bebasNeue(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    letterSpacing: 0.5,
    height: 1.08,
  );

  // Titles / Body / Labels — Montserrat
  static TextStyle get titleLarge => GoogleFonts.montserrat(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.2,
  );

  static TextStyle get titleMedium => GoogleFonts.montserrat(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static TextStyle get titleSmall => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
    letterSpacing: 0.2,
  );

  static TextStyle get bodyLarge => GoogleFonts.montserrat(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static TextStyle get bodyMedium => GoogleFonts.montserrat(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static TextStyle get bodySmall => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
  );

  static TextStyle get labelLarge => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1.1,
  );

  static TextStyle get labelMedium => GoogleFonts.montserrat(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
    letterSpacing: 1.0,
  );

  static TextStyle get labelSmall => GoogleFonts.montserrat(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.textTertiary,
    letterSpacing: 0.9,
  );

  // Telemetry / Numeric — Space Mono
  static TextStyle get monoLarge => GoogleFonts.spaceMono(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle get monoMedium => GoogleFonts.spaceMono(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get monoSmall => GoogleFonts.spaceMono(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
    letterSpacing: 0.3,
  );

  // Special styles
  static TextStyle get liveLabel => GoogleFonts.spaceMono(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.textOnRed,
    letterSpacing: 1.2,
  );

  static TextStyle get countdownNumber => GoogleFonts.spaceMono(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 0.5,
  );

  static TextStyle get tagline => GoogleFonts.montserrat(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 2.0,
    fontStyle: FontStyle.italic,
  );

  static TextStyle get position => GoogleFonts.spaceMono(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.racingGold,
  );
}

// =============================================================================
// SPACING & DIMENSIONS (Strict 0px Stitch corners)
// =============================================================================

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  // Sharp brutalist motorsport geometry
  static const double radiusSm = 0.0;
  static const double radiusMd = 0.0;
  static const double radiusLg = 0.0;
  static const double radiusXl = 0.0;
  static const double radiusCircular = 0.0;
}

// =============================================================================
// SHADOWS
// =============================================================================

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get redGlow => [
    BoxShadow(
      color: AppColors.f1Red.withValues(alpha: 0.35),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> get cardShadow => const [];

  static List<BoxShadow> get lightGlow => [
    BoxShadow(
      color: AppColors.f1Red.withValues(alpha: 0.75),
      blurRadius: 24,
      spreadRadius: 4,
    ),
  ];
}

// =============================================================================
// THEME DATA
// =============================================================================

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backgroundPrimary,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.f1Red,
      onPrimary: AppColors.textOnRed,
      secondary: AppColors.racingGold,
      onSecondary: AppColors.backgroundPrimary,
      surface: AppColors.backgroundCard,
      onSurface: AppColors.textPrimary,
      error: AppColors.redFlag,
    ),
    textTheme: TextTheme(
      displayLarge: AppTypography.displayLarge,
      displayMedium: AppTypography.displayMedium,
      headlineLarge: AppTypography.headlineLarge,
      headlineMedium: AppTypography.headlineMedium,
      headlineSmall: AppTypography.headlineSmall,
      titleLarge: AppTypography.titleLarge,
      titleMedium: AppTypography.titleMedium,
      titleSmall: AppTypography.titleSmall,
      bodyLarge: AppTypography.bodyLarge,
      bodyMedium: AppTypography.bodyMedium,
      bodySmall: AppTypography.bodySmall,
      labelLarge: AppTypography.labelLarge,
      labelMedium: AppTypography.labelMedium,
      labelSmall: AppTypography.labelSmall,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.backgroundPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      titleTextStyle: AppTypography.headlineMedium,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.backgroundPrimary,
      selectedItemColor: AppColors.textOnRed,
      unselectedItemColor: AppColors.textSecondary,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.backgroundCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.f1Red,
        foregroundColor: AppColors.textOnRed,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        textStyle: AppTypography.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        textStyle: AppTypography.labelLarge,
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.backgroundCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
    ),
    iconTheme: const IconThemeData(
      color: AppColors.textSecondary,
      size: 22,
    ),
  );

  /// System overlay style for full immersive dark UI
  static const SystemUiOverlayStyle systemOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.backgroundPrimary,
    systemNavigationBarIconBrightness: Brightness.light,
  );
}
