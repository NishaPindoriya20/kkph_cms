import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

// ==========================================
// 1. REUSABLE CUSTOM SHIMMER
// ==========================================
class CustomShimmer extends StatelessWidget {
  const CustomShimmer({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8.0,
    this.margin,
    this.shape = BoxShape.rectangle,
  });

  const CustomShimmer.circle({
    required double size,
    super.key,
    this.margin,
  }) : width = size,
       height = size,
       borderRadius = 0,
       shape = BoxShape.circle;
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Premium Hex Colors
    final base = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE0E0E0);
    final highlight = isDark ? const Color(0xFF3D3D3D) : const Color(0xFFF5F5F5);

    return Container(
      margin: margin,
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Container(
          width: width ?? double.infinity,
          height: height ?? 20,
          decoration: BoxDecoration(
            color: isDark ? Colors.black : Colors.white,
            shape: shape,
            borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
          ),
        ),
      ),
    );
  }
}
