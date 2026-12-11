import 'package:flutter/material.dart';

/// The colour themes of the first Dwaneeq.
enum ColourTheme { black, grey, blue, green, purple, red, yellow }

/// What Dwaneeq looks like: panels on a page, darker tiles inside them, and
/// buttons that fill with one strong colour when chosen.
final class Look extends ThemeExtension<Look> {
  const Look._({
    required this.page,
    required this.panel,
    required this.tile,
    required this.button,
    required this.chosen,
    required this.text,
    required this.isDark,
  });

  factory Look.of(ColourTheme theme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final (page, panel, chosen, text) = isDark
        ? switch (theme) {
            ColourTheme.black => (
              0xFF141414,
              0xFF222222,
              0xFFFFFFFF,
              0xFFF0F0F0,
            ),
            ColourTheme.grey => (
              0xFF1F1F1F,
              0xFF333333,
              0xFFB0B0B0,
              0xFFF0F0F0,
            ),
            ColourTheme.blue => (
              0xFF0F172A,
              0xFF1E293B,
              0xFF3B82F6,
              0xFFE0F2FE,
            ),
            ColourTheme.green => (
              0xFF0A2118,
              0xFF12382D,
              0xFF10B981,
              0xFFD1FAE5,
            ),
            ColourTheme.purple => (
              0xFF1E102B,
              0xFF321B4F,
              0xFFC084FC,
              0xFFF4F0FA,
            ),
            ColourTheme.red => (0xFF240C0C, 0xFF411919, 0xFFEF4444, 0xFFFEE2E2),
            ColourTheme.yellow => (
              0xFF1A170C,
              0xFF2C260F,
              0xFFFACC15,
              0xFFFFF7CD,
            ),
          }
        : switch (theme) {
            ColourTheme.black => (
              0xFFE8E8E8,
              0xFFFFFFFF,
              0xFF222222,
              0xFF0D0D0D,
            ),
            ColourTheme.grey => (
              0xFFEAEAEA,
              0xFFFAFAFA,
              0xFF6E6E6E,
              0xFF1E1E1E,
            ),
            ColourTheme.blue => (
              0xFFE1ECFF,
              0xFFFFFFFF,
              0xFF2563EB,
              0xFF0B1B33,
            ),
            ColourTheme.green => (
              0xFFD9F5E6,
              0xFFFFFFFF,
              0xFF0B7A55,
              0xFF0A2118,
            ),
            ColourTheme.purple => (
              0xFFEADDFB,
              0xFFFFFFFF,
              0xFF8B35D6,
              0xFF1D1426,
            ),
            ColourTheme.red => (0xFFFFE4E6, 0xFFFFFFFF, 0xFFD32F2F, 0xFF2C0F0F),
            ColourTheme.yellow => (
              0xFFFFF5C2,
              0xFFFFFEF8,
              0xFFFACC15,
              0xFF2C260F,
            ),
          };
    final panelColour = Color(panel);
    return Look._(
      page: Color(page),
      panel: panelColour,
      tile: Color.lerp(panelColour, Color(page), isDark ? 0.85 : 0.5)!,
      button: isDark
          ? Color.lerp(panelColour, Color(text), 0.09)!
          : Color.lerp(panelColour, Color(page), 0.9)!,
      chosen: Color(chosen),
      text: Color(text),
      isDark: isDark,
    );
  }

  static const gold = Color(0xFFE5B73B);

  /// Fills behind white text.
  static const incomeFill = Color(0xFF1B7F45);
  static const expenseFill = Color(0xFFC0353A);

  final Color page;
  final Color panel;
  final Color tile;
  final Color button;
  final Color chosen;
  final Color text;
  final bool isDark;

  Color get onChosen => onColour(chosen);
  Color get muted => Color.lerp(text, panel, 0.32)!;
  Color get line => Color.lerp(panel, text, isDark ? 0.22 : 0.18)!;

  /// Amounts written in green and red.
  Color get good => isDark ? const Color(0xFF6BD08F) : const Color(0xFF14693A);
  Color get bad => isDark ? const Color(0xFFFF9090) : const Color(0xFFB3262B);

  /// Bars, checked to differ for colour-blind people too.
  Color get incomeBar =>
      isDark ? const Color(0xFF2BB673) : const Color(0xFF008A17);
  Color get expenseBar =>
      isDark ? const Color(0xFFD63A3F) : const Color(0xFFEC4647);

  /// The order keeps neighbours apart for colour-blind people. Do not change
  /// it, and do not add a ninth.
  List<Color> get series => isDark
      ? const [
          Color(0xFF338CED),
          Color(0xFFE76624),
          Color(0xFF00A888),
          Color(0xFFD28E05),
          Color(0xFFE24D8B),
          Color(0xFF0AAC23),
          Color(0xFF9887EF),
          Color(0xFFEB6263),
        ]
      : const [
          Color(0xFF257DE0),
          Color(0xFFF47230),
          Color(0xFF00B894),
          Color(0xFFF2A600),
          Color(0xFFEE7FAC),
          Color(0xFF008A17),
          Color(0xFF6A4CE2),
          Color(0xFFEC4647),
        ];
  Color get otherSeries =>
      isDark ? const Color(0xFF8C8C8C) : const Color(0xFF9A9A9A);

  static Color onColour(Color fill) =>
      fill.computeLuminance() > 0.19 ? const Color(0xFF141414) : Colors.white;

  ThemeData get theme {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: chosen,
      onPrimary: onChosen,
      secondary: button,
      onSecondary: text,
      error: bad,
      onError: panel,
      surface: panel,
      onSurface: text,
      onSurfaceVariant: muted,
      outline: line,
      outlineVariant: line,
      surfaceTint: Colors.transparent,
      surfaceContainerHighest: button,
    );
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(corner),
    );
    OutlineInputBorder border(Color colour) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(corner),
      borderSide: BorderSide(color: colour, width: 2),
    );
    // Text styles of components replace the theme's, font included.
    final words = ThemeData(brightness: brightness).textTheme.labelLarge!;
    final buttonText = words.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: page,
      canvasColor: panel,
      splashFactory: InkRipple.splashFactory,
      extensions: [this],
      dividerTheme: DividerThemeData(color: line, thickness: 1.5, space: 32),
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: words.copyWith(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: panel,
        width: 250,
        shape: const RoundedRectangleBorder(),
      ),
      dialogTheme: DialogThemeData(backgroundColor: panel, shape: rounded),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: panel),
      popupMenuTheme: PopupMenuThemeData(color: button, shape: rounded),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: chosen,
        contentTextStyle: words.copyWith(color: onChosen, fontSize: 15),
        actionTextColor: onChosen,
        shape: rounded,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: rounded,
          minimumSize: const Size(64, 46),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: text,
          backgroundColor: button,
          shape: rounded,
          minimumSize: const Size(64, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: buttonText,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: text),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tile,
        labelStyle: TextStyle(color: muted),
        floatingLabelStyle: TextStyle(color: text),
        hintStyle: TextStyle(color: muted),
        border: border(line),
        enabledBorder: border(line),
        focusedBorder: border(chosen),
        errorBorder: border(bad),
        focusedErrorBorder: border(bad),
      ),
      listTileTheme: ListTileThemeData(
        horizontalTitleGap: 12,
        iconColor: text,
        textColor: text,
      ),
    );
  }

  static const double corner = 8;

  @override
  Look copyWith() => this;

  @override
  Look lerp(Look? other, double t) => t < 0.5 ? this : other ?? this;
}

extension BuildContextLook on BuildContext {
  Look get look => Theme.of(this).extension<Look>()!;
}
