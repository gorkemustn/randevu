import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Premium Berber" marka kimliği — sıcak neredeyse-siyah zemin, amber
/// gradyan vurgu, çay yeşili ikincil renk. Sistem açık/koyu moduna göre
/// değişmeyen, sabit tek bir tema — bu, uygulamanın kendi görsel kimliği.
class AppTheme {
  static const Color background = Color(0xFF121110);
  static const Color surfaceCard = Color(0xFF1D1B19);
  static const Color surfaceCardHigh = Color(0xFF242220);
  static const Color surfaceCardHighest = Color(0xFF2B2825);

  static const Color amberLight = Color(0xFFE8AD6B);
  static const Color amberDark = Color(0xFFC97F3E);
  static const Color amberSolid = Color(0xFFD99B5C);
  static const Color teal = Color(0xFF3E8677);
  static const Color danger = Color(0xFFC15B3F);

  static const Color textPrimary = Color(0xFFF5F1EC);
  static const Color textMuted = Color(0xFF9C958C);
  static const Color outline = Color(0xFF2C2926);

  static const LinearGradient amberGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [amberLight, amberDark],
  );

  static const ColorScheme _scheme = ColorScheme.dark(
    primary: amberSolid,
    onPrimary: Color(0xFF241505),
    primaryContainer: Color(0xFF3A2C1C),
    onPrimaryContainer: Color(0xFFF0C892),
    secondary: teal,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF1D3630),
    onSecondaryContainer: Color(0xFF9FCFC0),
    error: danger,
    onError: Colors.white,
    errorContainer: Color(0xFF3A1F17),
    onErrorContainer: Color(0xFFEDB29E),
    surface: background,
    onSurface: textPrimary,
    surfaceContainerLowest: background,
    surfaceContainerLow: Color(0xFF191715),
    surfaceContainer: surfaceCard,
    surfaceContainerHigh: surfaceCardHigh,
    surfaceContainerHighest: surfaceCardHighest,
    onSurfaceVariant: textMuted,
    outline: outline,
    outlineVariant: Color(0xFF201E1B),
  );

  static ThemeData theme() {
    const scheme = _scheme;
    final textTheme = _textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: textTheme.labelLarge?.copyWith(letterSpacing: 0),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: amberSolid),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceCardHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(color: textMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        elevation: 0,
        indicatorColor: const Color(0xFF3A2C1C),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? amberSolid
                : textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? amberSolid
                : textMuted,
            letterSpacing: 0,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? teal
              : surfaceCardHighest,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? teal.withValues(alpha: 0.35)
              : outline,
        ),
        trackOutlineColor:
            const WidgetStatePropertyAll(Colors.transparent),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: surfaceCard,
          foregroundColor: textMuted,
          selectedBackgroundColor: const Color(0xFF3A2C1C),
          selectedForegroundColor: amberSolid,
          side: const BorderSide(color: outline),
        ),
      ),
      dividerTheme: const DividerThemeData(color: outline, space: 1),
      visualDensity: VisualDensity.comfortable,
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    final base = GoogleFonts.manropeTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    ).apply(bodyColor: textPrimary, displayColor: textPrimary);

    TextStyle serif({required double size, FontWeight weight = FontWeight.w600}) =>
        GoogleFonts.fraunces(
          fontSize: size,
          fontWeight: weight,
          color: textPrimary,
          height: 1.05,
        );

    return base.copyWith(
      displayLarge: serif(size: 64),
      displayMedium: serif(size: 44),
      displaySmall: serif(size: 34),
      headlineLarge: serif(size: 30),
      headlineMedium: serif(size: 26),
      headlineSmall: serif(size: 22),
      titleLarge: serif(size: 20, weight: FontWeight.w600),
      titleMedium: GoogleFonts.manrope(
          fontSize: 16, fontWeight: FontWeight.w700, color: textPrimary),
      bodyLarge: GoogleFonts.manrope(fontSize: 16, color: textPrimary),
      bodyMedium: GoogleFonts.manrope(fontSize: 14, color: textMuted),
      labelLarge: GoogleFonts.manrope(
          fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary),
      labelSmall: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        color: amberSolid,
      ),
    );
  }
}
