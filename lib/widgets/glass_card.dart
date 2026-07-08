import 'package:glassmorphism/glassmorphism.dart';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(20),
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassmorphicContainer(
      width: width ?? double.infinity,
      height: height ?? 0,
      borderRadius: borderRadius,
      blur: 18,
      alignment: Alignment.center,
      border: 1.5,
      linearGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.02)]
            : [Colors.white.withOpacity(0.55), Colors.white.withOpacity(0.25)],
      ),
      borderGradient: LinearGradient(
        colors: [
          Colors.white.withOpacity(isDark ? 0.15 : 0.6),
          Colors.white.withOpacity(0.05),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Variant that sizes itself to its content instead of a fixed height,
/// since GlassmorphicContainer requires an explicit height.
class GlassCardAuto extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const GlassCardAuto({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: isDark ? Colors.white.withOpacity(0.06) : Colors.white.withOpacity(0.45),
        border: Border.all(
          color: Colors.white.withOpacity(isDark ? 0.12 : 0.6),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
