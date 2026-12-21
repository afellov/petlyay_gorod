import 'package:flutter/material.dart';

/// Цветовые состояния текстовых полей из секции «Взаимодействия» в Фигме:
/// обычное, фокус (`#F7D6E3`/`#371727` + `#DC3978`) и ошибка (`#F7D6D7`/`#371718` + `#BA0003`).
class AuthInputPalette {
  const AuthInputPalette({
    required this.fillColor,
    required this.borderColor,
    required this.borderWidth,
    required this.iconColor,
    required this.textColor,
    required this.hintColor,
  });

  final Color fillColor;
  final Color borderColor;
  final double borderWidth;
  final Color iconColor;
  final Color textColor;
  final Color hintColor;

  static const Color focusAccent = Color(0xFFDC3978);
  static const Color errorAccent = Color(0xFFBA0003);

  factory AuthInputPalette.resolve({
    required bool isDark,
    required bool focused,
    required bool hasError,
    Color? defaultFill,
    Color? defaultBorder,
    Color? defaultIconColor,
    Color? defaultTextColor,
    Color? defaultHintColor,
  }) {
    if (hasError) {
      return AuthInputPalette(
        fillColor: isDark ? const Color(0xFF371718) : const Color(0xFFF7D6D7),
        borderColor: errorAccent,
        borderWidth: 2.0,
        iconColor: errorAccent,
        textColor: errorAccent,
        hintColor: errorAccent.withValues(alpha: 0.72),
      );
    }
    if (focused) {
      return AuthInputPalette(
        fillColor: isDark ? const Color(0xFF371727) : const Color(0xFFF7D6E3),
        borderColor: focusAccent,
        borderWidth: 2.0,
        iconColor: focusAccent,
        textColor: focusAccent,
        hintColor: focusAccent.withValues(alpha: 0.72),
      );
    }
    return AuthInputPalette(
      fillColor: defaultFill ?? (isDark ? const Color(0xFF000000) : Colors.white),
      borderColor: defaultBorder ??
          (isDark
              ? Colors.white.withValues(alpha: 0.50)
              : Colors.black.withValues(alpha: 0.50)),
      borderWidth: 1.0,
      iconColor: defaultIconColor ?? const Color(0xFF808080),
      textColor: defaultTextColor ?? (isDark ? Colors.white : Colors.black),
      hintColor: defaultHintColor ??
          (isDark
              ? Colors.white.withValues(alpha: 0.50)
              : Colors.black.withValues(alpha: 0.45)),
    );
  }
}
