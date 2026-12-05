import 'package:flutter/material.dart';

class PasswordTextField extends StatefulWidget {
  final String hint;
  final IconData prefixIcon; // Иконка слева (замочек)

  final TextEditingController? controller;

  const PasswordTextField({
    super.key,
    required this.hint,
    required this.prefixIcon,
    this.controller,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _isObscure = true;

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
      controller: widget.controller,
      obscureText: _isObscure,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        filled: true,
        fillColor: fillColor,
        hintText: widget.hint,
        hintStyle: TextStyle(color: hintColor, fontFamily: 'Arial'),
        prefixIcon: Icon(widget.prefixIcon, color: iconColor),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        suffixIcon: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _isObscure = !_isObscure;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Icon(
              _isObscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: iconColor,
            ),
          ),
        ),
        border: outlineBorder,
        enabledBorder: outlineBorder,
        focusedBorder: focusedBorder,
      ),
    );
  }
}
