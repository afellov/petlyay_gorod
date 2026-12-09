import 'package:flutter/material.dart';

class CustomCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const CustomCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const pink = Color(0xFFDC3978);
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: value
              ? pink
              : (isDark ? const Color(0xFF1F1A20) : Colors.white),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: value ? pink : const Color(0xFF808080),
            width: 1.5,
          ),
        ),
        child: value
            ? const Icon(Icons.check, color: Colors.white, size: 17)
            : null,
      ),
    );
  }
}
