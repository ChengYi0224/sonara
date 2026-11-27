import 'package:flutter/material.dart';

/// Sonara 設計語彙：暖灰底 + 靛紫主色，語意色（新增 / 流失 / 提醒）獨立於主色，
/// 讓「退追」這類負面訊號不會和品牌色混在一起。
class SonaraColors extends ThemeExtension<SonaraColors> {
  final Color gained;
  final Color gainedContainer;
  final Color lost;
  final Color lostContainer;
  final Color warn;
  final Color warnContainer;
  final Color muted;
  final Color subtle;
  final Color hairline;

  const SonaraColors({
    required this.gained,
    required this.gainedContainer,
    required this.lost,
    required this.lostContainer,
    required this.warn,
    required this.warnContainer,
    required this.muted,
    required this.subtle,
    required this.hairline,
  });

  static const light = SonaraColors(
    gained: Color(0xFF1F8A5B),
    gainedContainer: Color(0xFFDDF3E8),
    lost: Color(0xFFD93F4C),
    lostContainer: Color(0xFFFCE3E5),
    warn: Color(0xFFB86E00),
    warnContainer: Color(0xFFFFEFD6),
    muted: Color(0xFF6B6674),
    subtle: Color(0xFF9A95A3),
    hairline: Color(0xFFE8E4EC),
  );

  static const dark = SonaraColors(
    gained: Color(0xFF55C996),
    gainedContainer: Color(0xFF15372A),
    lost: Color(0xFFFF7A84),
    lostContainer: Color(0xFF45191E),
    warn: Color(0xFFFFB84D),
    warnContainer: Color(0xFF43300F),
    muted: Color(0xFFA9A3B3),
    subtle: Color(0xFF7A7484),
    hairline: Color(0xFF2E2A35),
  );

  @override
  SonaraColors copyWith({
    Color? gained,
    Color? gainedContainer,
    Color? lost,
    Color? lostContainer,
    Color? warn,
    Color? warnContainer,
    Color? muted,
    Color? subtle,
    Color? hairline,
  }) {
    return SonaraColors(
      gained: gained ?? this.gained,
      gainedContainer: gainedContainer ?? this.gainedContainer,
      lost: lost ?? this.lost,
      lostContainer: lostContainer ?? this.lostContainer,
      warn: warn ?? this.warn,
      warnContainer: warnContainer ?? this.warnContainer,
      muted: muted ?? this.muted,
      subtle: subtle ?? this.subtle,
      hairline: hairline ?? this.hairline,
    );
  }

  @override
  SonaraColors lerp(SonaraColors? other, double t) {
    if (other == null) return this;
    return SonaraColors(
      gained: Color.lerp(gained, other.gained, t)!,
      gainedContainer: Color.lerp(gainedContainer, other.gainedContainer, t)!,
      lost: Color.lerp(lost, other.lost, t)!,
      lostContainer: Color.lerp(lostContainer, other.lostContainer, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnContainer: Color.lerp(warnContainer, other.warnContainer, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
    );
  }
}

extension SonaraThemeX on BuildContext {
  SonaraColors get sonara => Theme.of(this).extension<SonaraColors>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

class AppRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double pill = 999;
}

class AppTheme {
  static const _seed = Color(0xFF5B3FD6);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
    ).copyWith(
      primary: const Color(0xFF5B3FD6),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFECE6FF),
      onPrimaryContainer: const Color(0xFF2A1673),
      surface: const Color(0xFFF7F5F9),
      onSurface: const Color(0xFF1C1921),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFFFFFF),
      surfaceContainer: const Color(0xFFF0EDF3),
      surfaceContainerHigh: const Color(0xFFEAE6EE),
      outline: const Color(0xFFD9D4DF),
      outlineVariant: const Color(0xFFE8E4EC),
    );
    return _build(scheme, SonaraColors.light);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFB3A3FF),
      onPrimary: const Color(0xFF22115E),
      primaryContainer: const Color(0xFF3A2A86),
      onPrimaryContainer: const Color(0xFFE7E0FF),
      surface: const Color(0xFF121016),
      onSurface: const Color(0xFFEDE9F2),
      surfaceContainerLowest: const Color(0xFF0D0B10),
      surfaceContainerLow: const Color(0xFF1A171F),
      surfaceContainer: const Color(0xFF221F28),
      surfaceContainerHigh: const Color(0xFF2B2732),
      outline: const Color(0xFF3B3642),
      outlineVariant: const Color(0xFF2E2A35),
    );
    return _build(scheme, SonaraColors.dark);
  }

  static ThemeData _build(ColorScheme scheme, SonaraColors sonara) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: scheme.brightness,
    );

    final text = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
        height: 1.05,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        letterSpacing: 0.4,
        fontWeight: FontWeight.w600,
      ),
    );

    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: scheme.outline),
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      extensions: [sonara],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: sonara.hairline),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: sonara.hairline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        hintStyle: TextStyle(color: sonara.subtle),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: scheme.outline),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        labelStyle: text.labelLarge,
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          side: BorderSide(color: scheme.outline),
          selectedBackgroundColor: scheme.onSurface,
          selectedForegroundColor: scheme.surface,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : sonara.muted,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        iconColor: sonara.muted,
      ),
    );
  }
}
