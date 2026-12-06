import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Identité visuelle de MIAGED : noir et blanc éditorial, angles droits,
/// titres en Bodoni (mode / magazine), interface en Jost (géométrique).
abstract final class AppColors {
  static const Color ink = Color(0xFF111111);
  static const Color paper = Colors.white;
  static const Color mist = Color(0xFFF3F1EE);
  static const Color line = Color(0xFFE4E2DF);
  static const Color muted = Color(0xFF8C8A87);
  static const Color sale = Color(0xFFD0142C);
}

abstract final class AppTheme {
  /// Les polices sont téléchargées depuis Google Fonts ; les tests
  /// désactivent ce téléchargement (pas de réseau) via [useGoogleFonts].
  static bool useGoogleFonts = true;

  /// Police d'affichage (logo, grands titres).
  static TextStyle display({
    double size = 32,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.ink,
    double letterSpacing = 0,
    FontStyle style = FontStyle.normal,
  }) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      fontStyle: style,
      height: 1.05,
    );
    return useGoogleFonts ? GoogleFonts.bodoniModa(textStyle: base) : base;
  }

  /// Petit libellé en majuscules espacées (boutons, onglets, prix).
  static TextStyle label({
    double size = 12,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.ink,
    double letterSpacing = 1.4,
  }) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
    return useGoogleFonts ? GoogleFonts.jost(textStyle: base) : base;
  }

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.ink,
      primary: AppColors.ink,
      onPrimary: Colors.white,
      secondary: AppColors.sale,
      error: AppColors.sale,
      surface: AppColors.paper,
    );
    final baseText = ThemeData.light().textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );
    final textTheme = useGoogleFonts
        ? GoogleFonts.jostTextTheme(baseText)
        : baseText;

    const square = RoundedRectangleBorder();
    final buttonText = label(size: 13, weight: FontWeight.w600);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.paper,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: label(
          size: 14,
          weight: FontWeight.w600,
          letterSpacing: 3,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        labelStyle: label(size: 13, color: AppColors.muted, letterSpacing: 0.8),
        floatingLabelStyle: label(size: 13, letterSpacing: 0.8),
        hintStyle: label(size: 13, color: AppColors.muted, letterSpacing: 0.4),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.line),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.ink, width: 1.4),
        ),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: square,
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.line,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: square,
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.ink),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ink,
          textStyle: label(size: 12, weight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.line),
        ),
        labelStyle: label(size: 12),
        backgroundColor: AppColors.paper,
        selectedColor: AppColors.ink,
        secondarySelectedColor: AppColors.ink,
        showCheckmark: false,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.paper,
        elevation: 0,
        selectedItemColor: AppColors.ink,
        unselectedItemColor: const Color(0xFFB5B3B0),
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: label(size: 10, weight: FontWeight.w700),
        unselectedLabelStyle: label(size: 10),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: const RoundedRectangleBorder(),
        contentTextStyle: label(
          size: 12,
          color: Colors.white,
          letterSpacing: 0.6,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(),
        showDragHandle: true,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.ink
              : AppColors.line,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
