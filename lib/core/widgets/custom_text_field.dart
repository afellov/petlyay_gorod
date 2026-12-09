import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String hint;
  final IconData icon;
  final bool isPassword;
  final IconData? suffixIcon;

  final TextEditingController? controller; // берет данные из input

  const CustomTextField({
    super.key,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.suffixIcon,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? const Color(0xFF1F1A20) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.50)
        : Colors.black.withValues(alpha: 0.50);
    final hintColor = isDark
        ? Colors.white.withValues(alpha: 0.50)
        : Colors.black.withValues(alpha: 0.40);
    final iconColor = isDark
        ? Colors.white.withValues(alpha: 0.65)
        : const Color(0xFF808080);

    final outlineBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: borderColor, width: 1.0),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: Color(0xFFDC3978), width: 1.5),
    );

    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        filled: true,
        fillColor: fillColor,
        hintText: hint,
        hintStyle: TextStyle(color: hintColor, fontFamily: 'Arial'),
        prefixIcon: Icon(icon, color: iconColor),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: iconColor)
            : null,
        border: outlineBorder,
        enabledBorder: outlineBorder,
        focusedBorder: focusedBorder,
      ),
    );
  }
}
