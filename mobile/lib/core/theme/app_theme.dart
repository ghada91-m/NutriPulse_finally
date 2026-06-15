import 'package:flutter/material.dart';

// ── Custom colour tokens ─────────────────────────────────────────────────────
//
// Extend Material 3's ColorScheme with the app-specific tokens that have no
// direct Material equivalent.  Access anywhere via:
//
//   Theme.of(context).appColors          ← convenience extension below
//   Theme.of(context).extension<AppColorTokens>()!
//
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  final Color background;
  final Color cardSurface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color chipBackground; // subtle tinted highlight
  final Color accentYellow;   // BMI card background
  final Color tintedGreen;    // Lifestyle card background

  const AppColorTokens({
    required this.background,
    required this.cardSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.chipBackground,
    required this.accentYellow,
    required this.tintedGreen,
  });

  @override
  AppColorTokens copyWith({
    Color? background,
    Color? cardSurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? chipBackground,
    Color? accentYellow,
    Color? tintedGreen,
  }) =>
      AppColorTokens(
        background: background ?? this.background,
        cardSurface: cardSurface ?? this.cardSurface,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        border: border ?? this.border,
        chipBackground: chipBackground ?? this.chipBackground,
        accentYellow: accentYellow ?? this.accentYellow,
        tintedGreen: tintedGreen ?? this.tintedGreen,
      );

  @override
  AppColorTokens lerp(AppColorTokens? other, double t) {
    if (other == null) return this;
    return AppColorTokens(
      background: Color.lerp(background, other.background, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
      accentYellow: Color.lerp(accentYellow, other.accentYellow, t)!,
      tintedGreen: Color.lerp(tintedGreen, other.tintedGreen, t)!,
    );
  }

  // ── Palettes ──────────────────────────────────────────────────────────────

  static const light = AppColorTokens(
    background: Color(0xFFF7FBF8),
    cardSurface: Colors.white,
    textPrimary: Color(0xFF1F2D2A),
    textSecondary: Color(0xFF6F7D76),
    border: Color(0xFFD8E8DE),
    chipBackground: Color(0xFFEAF6EF),
    accentYellow: Color(0xFFF5F9A8),
    tintedGreen: Color(0xFFE5F1EA),
  );

  static const dark = AppColorTokens(
    background: Color(0xFF0F1512),
    cardSurface: Color(0xFF1C2820),
    textPrimary: Color(0xFFE8F0EC),
    textSecondary: Color(0xFF8FB5A0),
    border: Color(0xFF2A3D34),
    chipBackground: Color(0xFF1A3025),
    accentYellow: Color(0xFF252B14),
    tintedGreen: Color(0xFF162419),
  );
}

// ── Convenience extension on BuildContext ────────────────────────────────────

extension AppThemeContext on BuildContext {
  /// Shorthand for the app-specific colour tokens.
  AppColorTokens get appColors =>
      Theme.of(this).extension<AppColorTokens>()!;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

// ── ThemeData factory ────────────────────────────────────────────────────────

sealed class AppTheme {
  static const _seed = Color(0xFF0B7A3B);

  static ThemeData get light => _build(Brightness.light, AppColorTokens.light);
  static ThemeData get dark  => _build(Brightness.dark,  AppColorTokens.dark);

  static ThemeData _build(Brightness brightness, AppColorTokens tokens) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: tokens.background,
      extensions: [tokens],

      // ── Cards ──────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        elevation: 0,
        color: tokens.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // ── AppBar ─────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: tokens.background,
        foregroundColor: tokens.textPrimary,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: tokens.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),

      // ── Divider ────────────────────────────────────────────────────────
      dividerColor: tokens.border,
      dividerTheme: DividerThemeData(color: tokens.border, space: 0),

      // ── ListTile ───────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        titleTextStyle: TextStyle(
          color: tokens.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),

      // ── Switch ─────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary.withValues(alpha: 0.25)
              : tokens.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Input fields ───────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.cardSurface,
        hintStyle: TextStyle(color: tokens.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: scheme.primary.withValues(alpha: 0.30),
            width: 1.5,
          ),
        ),
      ),

      // ── Elevated / Outlined buttons ────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      // ── SnackBar ───────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
