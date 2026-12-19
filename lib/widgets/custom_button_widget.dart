import 'package:complain_management/widgets/custom_circular_indicator.dart';
import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';

class CustomButtonWidget extends StatelessWidget {
  const CustomButtonWidget({
    required this.width,
    required this.onTap,
    required this.text,
    this.isLoading = false,
    this.height = 55,
    this.fontSize = 18,
    this.iconsize,
    this.butttonColor,
    this.textColor,
    this.bordercolor,
    this.borderRadius,
    this.indicatorColor,
    this.icon,
    super.key,
  });

  final String text;
  final double? width;
  final VoidCallback onTap;
  final Color? butttonColor;
  final Color? textColor;
  final bool isLoading;
  final double height;
  final double? borderRadius;
  final double fontSize;
  final Color? bordercolor;
  final Color? indicatorColor;
  final double ? iconsize;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final effectiveBgColor = butttonColor ?? Theme.of(context).colorScheme.primary;
    final effectiveTextColor = textColor ?? Theme.of(context).colorScheme.onPrimary;
    final effectiveBorderColor = bordercolor ?? Colors.transparent;

    return PopScope(
      canPop: !isLoading,
      child: SizedBox(
        height: context.sp(height),
        width: width,
        child: Material(
          color: effectiveBgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 10.sp(context)),
            side: BorderSide(color: bordercolor != null ? effectiveBorderColor : Colors.transparent, width: bordercolor != null ? 1 : 0),
          ),

          child: InkWell(
            onTap: isLoading ? null : onTap,
            child: Center(
              child: isLoading
                  ? CustomCircularProgressIndicator(widthAndHeight: 20.sp(context), color: indicatorColor)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, color: effectiveTextColor, size: iconsize ?? context.sp(22)), SizedBox(width: context.sp(10))],
                        Text(
                          text,
                          //context.tr(text),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: context.sp(fontSize), color: effectiveTextColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
