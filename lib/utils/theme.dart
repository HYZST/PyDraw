import 'package:flutter/material.dart';

/// [AppTheme] 极客风深色主题 — VS Code / GitHub Dark 风格。
class AppTheme {
  static const Color bg = Color(0xFF0D1117);
  static const Color surface = Color(0xFF161B22);
  static const Color surface2 = Color(0xFF1E1E1E);
  static const Color border = Color(0xFF30363D);
  static const Color primary = Color(0xFF58A6FF);
  static const Color accent = Color(0xFF79C0FF);
  static const Color textPrimary = Color(0xFFE6EDF3);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color barDefault = Color(0xFF58A6FF);
  static const Color barComparing = Color(0xFFF0C929);
  static const Color barSwapping = Color(0xFFF85149);
  static const Color barSorted = Color(0xFF3FB950);
  static const Color barPivot = Color(0xFFBC8CFF);
  static const Color codeBg = Color(0xFF252526);
  static const Color codeHighlightBg = Color(0xFF2A2D3E);
  static const Color codeLineNum = Color(0xFF636D83);
  static const Color codeText = Color(0xFFE6EDF3);
  static const Color btnBg = Color(0xFF21262D);
  static const Color cardBg = Color(0xFF161B22);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        useMaterial3: false,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: accent,
          surface: surface,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true, elevation: 0,
          backgroundColor: surface, foregroundColor: textPrimary,
        ),
        cardTheme: const CardThemeData(
          color: cardBg, elevation: 0,
        ),
        dividerTheme: const DividerThemeData(color: border, space: 1),
      );
}
