import 'package:material_ui/material_ui.dart';

/// Palette from the design mockup (docs/mockup/Main.dc.html), available as
/// `AppColors.of(context)` for the few places Material roles don't cover.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.panel,
    required this.raised,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.ok,
    required this.okSoft,
    required this.warn,
    required this.danger,
    required this.inBg,
    required this.outBg,
    required this.fieldBorder,
    required this.footer,
    required this.dashed,
  });

  /// App background (behind the message list).
  final Color bg;

  /// Side panels, header and publish bar.
  final Color panel;

  /// Chips, badges and segmented-control tracks.
  final Color raised;

  /// Borders and dividers.
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color ok;
  final Color okSoft;
  final Color warn;
  final Color danger;

  /// Received and published message cards.
  final Color inBg;
  final Color outBg;

  /// Input borders on form cards.
  final Color fieldBorder;

  /// Form footer background.
  final Color footer;

  /// Dashed outline of file pickers.
  final Color dashed;

  static const light = AppColors(
    bg: Color(0xFFF4F5F7),
    panel: Color(0xFFFFFFFF),
    raised: Color(0xFFECEEF2),
    line: Color(0xFFDEE2E8),
    text: Color(0xFF14171C),
    muted: Color(0xFF586070),
    accent: Color(0xFF3557D6),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0x1A3557D6),
    ok: Color(0xFF1A7F37),
    okSoft: Color(0x1F1A7F37),
    warn: Color(0xFFB26A00),
    danger: Color(0xFFC62828),
    inBg: Color(0xFFFFFFFF),
    outBg: Color(0x123557D6),
    fieldBorder: Color(0xFFC4CAD4),
    footer: Color(0xFFFAFBFC),
    dashed: Color(0xFF8A93A3),
  );

  static const dark = AppColors(
    bg: Color(0xFF0E1014),
    panel: Color(0xFF15181E),
    raised: Color(0xFF232833),
    line: Color(0xFF2A303B),
    text: Color(0xFFE7EAF0),
    muted: Color(0xFFA3ACBB),
    accent: Color(0xFF7C9CFF),
    onAccent: Color(0xFF0E1014),
    accentSoft: Color(0x247C9CFF),
    ok: Color(0xFF3FB950),
    okSoft: Color(0x263FB950),
    warn: Color(0xFFE3A008),
    danger: Color(0xFFFF7B72),
    inBg: Color(0xFF171B22),
    outBg: Color(0x1A7C9CFF),
    fieldBorder: Color(0xFF3A4250),
    footer: Color(0xFF12151A),
    dashed: Color(0xFF5E6778),
  );

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>() ?? light;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      bg: l(bg, other.bg),
      panel: l(panel, other.panel),
      raised: l(raised, other.raised),
      line: l(line, other.line),
      text: l(text, other.text),
      muted: l(muted, other.muted),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentSoft: l(accentSoft, other.accentSoft),
      ok: l(ok, other.ok),
      okSoft: l(okSoft, other.okSoft),
      warn: l(warn, other.warn),
      danger: l(danger, other.danger),
      inBg: l(inBg, other.inBg),
      outBg: l(outBg, other.outBg),
      fieldBorder: l(fieldBorder, other.fieldBorder),
      footer: l(footer, other.footer),
      dashed: l(dashed, other.dashed),
    );
  }
}

/// Light and dark themes in the mockup's palette, with Inter for text and
/// JetBrains Mono for topics and payloads (both bundled in assets/fonts).
abstract final class AppTheme {
  static const Color seed = Color(0xFF3557D6);

  /// Font family for topics, URLs and payloads.
  static const String mono = 'JetBrainsMono';
  static const String sans = 'Inter';

  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness).copyWith(
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSoft,
      onPrimaryContainer: c.text,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: c.text,
      surface: c.panel,
      onSurface: c.text,
      onSurfaceVariant: c.muted,
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.panel,
      surfaceContainer: c.panel,
      surfaceContainerHigh: c.raised,
      surfaceContainerHighest: c.raised,
      outline: c.line,
      outlineVariant: c.line,
      error: c.danger,
    );
    final base = ThemeData(brightness: brightness, fontFamily: sans, useMaterial3: true);
    final radius = BorderRadius.circular(8);
    final buttonShape = RoundedRectangleBorder(borderRadius: radius);
    const buttonSize = Size(0, 36);
    const buttonText = TextStyle(fontFamily: sans, fontWeight: FontWeight.w600, fontSize: 13);

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      // Hover/focus highlight in menus and dropdown lists.
      hoverColor: c.text.withValues(alpha: 0.05),
      focusColor: c.accentSoft,
      highlightColor: c.text.withValues(alpha: 0.06),
      canvasColor: c.panel,
      visualDensity: VisualDensity.standard,
      extensions: [c],
      textTheme: base.textTheme.apply(bodyColor: c.text, displayColor: c.text),
      dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.panel,
        foregroundColor: c.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: c.line)),
        titleTextStyle: TextStyle(fontFamily: sans, fontSize: 15, fontWeight: FontWeight.w700, color: c.text),
      ),
      cardTheme: CardThemeData(
        color: c.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.line),
        ),
      ),
      dialogTheme: DialogThemeData(backgroundColor: c.panel, surfaceTintColor: Colors.transparent),
      // Menus float above the panels: a raised fill in dark mode, a visible
      // border, rounded corners and a soft shadow.
      popupMenuTheme: PopupMenuThemeData(
        color: brightness == Brightness.dark ? c.raised : c.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: brightness == Brightness.dark ? 0.6 : 0.18),
        position: PopupMenuPosition.under,
        menuPadding: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: brightness == Brightness.dark ? const Color(0xFF353C49) : c.line),
        ),
        textStyle: TextStyle(fontFamily: sans, fontSize: 13.5, color: c.text),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: c.bg,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.accent, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          side: BorderSide(color: c.line),
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: buttonShape, textStyle: buttonText),
      ),
      listTileTheme: ListTileThemeData(
        selectedColor: c.text,
        selectedTileColor: c.accentSoft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      switchTheme: SwitchThemeData(trackOutlineColor: WidgetStatePropertyAll(c.line)),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        elevation: 3,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        extendedTextStyle: const TextStyle(fontFamily: sans, fontWeight: FontWeight.w600, fontSize: 15),
      ),
    );
  }
}
