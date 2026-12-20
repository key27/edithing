import 'package:flutter/material.dart';

class PencilKeyboardLogo extends StatelessWidget {
  final double size;
  final bool isDark;

  const PencilKeyboardLogo({
    super.key,
    this.size = 24.0,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final keyboardColor =
        isDark ? const Color(0xFF89B4FA) : const Color(0xFF1E66F5);
    final pencilColor =
        isDark ? const Color(0xFFFAB387) : const Color(0xFFFE640B);

    return Container(
      width: size + 6,
      height: size + 6,
      decoration: BoxDecoration(
        color: isDark ? const Color(0x25FFFFFF) : const Color(0x45FFFFFF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0x3389B4FA) : const Color(0x441E66F5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? const Color(0xFF89B4FA) : const Color(0xFF1E66F5))
                .withValues(alpha: 0.25),
            blurRadius: 6,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Computer keyboard icon
          Positioned(
            bottom: 2,
            child: Icon(
              Icons.keyboard_alt_outlined,
              size: size * 0.82,
              color: keyboardColor,
            ),
          ),
          // Pencil hovering directly over the keyboard
          Positioned(
            top: 1,
            right: 1,
            child: Transform.rotate(
              angle: -0.38,
              child: Icon(
                Icons.edit_rounded,
                size: size * 0.65,
                color: pencilColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
