import 'package:flutter/material.dart';
import 'package:walk_city/core/widgets/auth_input_style.dart';

class CustomTextField extends StatefulWidget {
  final String hint;
  final IconData icon;
  final bool isPassword;
  final IconData? suffixIcon;
  final bool hasError;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;

  final TextEditingController? controller;

  const CustomTextField({
    super.key,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.suffixIcon,
    this.hasError = false,
    this.onChanged,
    this.keyboardType,
    this.controller,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = AuthInputPalette.resolve(
      isDark: isDark,
      focused: _focused,
      hasError: widget.hasError,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(
        color: palette.borderColor,
        width: palette.borderWidth,
      ),
    );

    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      obscureText: widget.isPassword,
      keyboardType: widget.keyboardType,
      onChanged: widget.onChanged,
      cursorColor: palette.borderColor,
      style: TextStyle(
        color: palette.textColor,
        fontFamily: 'Arial',
        fontSize: 18,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: palette.fillColor,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        hintText: widget.hint,
        hintStyle: TextStyle(
          color: palette.hintColor,
          fontFamily: 'Arial',
          fontSize: 18,
        ),
        prefixIcon: Icon(widget.icon, color: palette.iconColor),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        suffixIcon: widget.suffixIcon != null
            ? Icon(widget.suffixIcon, color: palette.iconColor)
            : null,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}
