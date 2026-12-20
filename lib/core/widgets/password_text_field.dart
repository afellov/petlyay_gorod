import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/widgets/auth_input_style.dart';

class PasswordTextField extends StatefulWidget {
  final String hint;
  final IconData prefixIcon;
  final bool hasError;
  final ValueChanged<String>? onChanged;

  final TextEditingController? controller;

  const PasswordTextField({
    super.key,
    required this.hint,
    required this.prefixIcon,
    this.hasError = false,
    this.onChanged,
    this.controller,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isObscure = true;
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

    final suffixColor = (widget.hasError || _focused)
        ? palette.iconColor
        : const Color(0xFF999999);

    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      obscureText: _isObscure,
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
        prefixIcon: Icon(widget.prefixIcon, color: palette.iconColor),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        suffixIcon: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _isObscure = !_isObscure),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _isObscure
                ? SvgPicture.asset(
                    AppAssets.fieldEyeglasses,
                    width: 26,
                    height: 21,
                    colorFilter: ColorFilter.mode(suffixColor, BlendMode.srcIn),
                  )
                : Icon(
                    Icons.visibility_outlined,
                    size: 26,
                    color: suffixColor,
                  ),
          ),
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}
