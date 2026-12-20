import 'dart:ui';
import 'package:flutter/material.dart';

class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final bool isDark;
  final Border? border;
  final List<BoxShadow>? shadows;
  final double blurSigma;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 14.0,
    this.margin,
    this.padding,
    required this.isDark,
    this.border,
    this.shadows,
    this.blurSigma = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    final glassColor = isDark
        ? const Color(0x38181825)
        : const Color(0x50FFFFFF);

    final borderColor = isDark
        ? const Color(0x30FFFFFF)
        : const Color(0x70FFFFFF);

    final glassGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [
              Color(0x48313244),
              Color(0x20181825),
            ]
          : const [
              Color(0x80FFFFFF),
              Color(0x30FFFFFF),
            ],
    );

    final innerDecoration = BoxDecoration(
      color: glassColor,
      gradient: glassGradient,
      borderRadius: BorderRadius.circular(borderRadius),
      border: border ?? Border.all(color: borderColor, width: 1.2),
    );

    Widget innerContent = Container(
      padding: padding,
      decoration: innerDecoration,
      child: child,
    );

    if (blurSigma > 0) {
      innerContent = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: innerContent,
        ),
      );
    } else {
      innerContent = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: innerContent,
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadows ??
            [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.3)
                    : const Color(0x12000000),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
      ),
      child: innerContent,
    );
  }
}
