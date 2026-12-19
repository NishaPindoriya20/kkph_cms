import 'package:complain_management/utils/num_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

enum CustomTextFormFieldBorder { none, outline, underline }

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    // --- Core Functional Properties ---
    this.controller,
    this.focusNode,
    this.nextFocus,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.onFocusChanged,
    this.onDoneKeyPressed,

    // --- Behavior Properties ---
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
    this.isPassword = false,
    this.isDropdown = false,
    this.enabled = true,
    this.autofocus = false,
    this.unfocusOnDone = true,
    this.allowOnlySingleDecimalPoint = false,
    this.inputFormatters,
    this.maxLength,
    this.maxLines,
    this.minLines,
    this.expands = false,

    // --- Border & Type ---
    this.borderType = CustomTextFormFieldBorder.none,
    this.borderRadius,
    this.borderWidth = 1.0,
    this.borderColor,

    // --- Label Styling ---
    this.labelText,
    this.labelStyle,
    this.labelFontSize,
    this.labelColor,
    this.labelFontWeight,

    // --- Hint Styling ---
    this.hintText,
    this.hintStyle,
    this.hintFontSize,
    this.hintColor,
    this.hintMaxLines,

    // --- Input Text Styling ---
    this.inputTextStyle,
    this.fontSize,
    this.textColor,
    this.fontWeight,
    this.cursorColor,

    // --- Error Styling ---
    this.errorStyle,
    this.errorFontSize,
    this.errorColor,

    // --- Icons & Extras ---
    this.prefixIcon,
    this.prefixIconUrl, // Future implementation support
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.counterStyle,

    // --- Decoration ---
    this.fillColor,
    this.contentPadding,
    this.boxShadow,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.border,
    this.isDense = true,
    this.obscureColor,

    this.enableShake = true,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final Function(String)? onFieldSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onFocusChanged;
  final VoidCallback? onDoneKeyPressed;

  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool readOnly;
  final bool isPassword;
  final bool isDropdown;
  final bool enabled;
  final bool autofocus;
  final bool unfocusOnDone;
  final bool allowOnlySingleDecimalPoint;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final int? maxLines;
  final int? hintMaxLines;
  final int? minLines;
  final bool expands;

  final CustomTextFormFieldBorder borderType;
  final double? borderRadius;
  final double borderWidth;
  final Color? borderColor;
  final Color? obscureColor;

  final String? labelText;
  final String? hintText;
  final Widget? prefixIcon;
  final String? prefixIconUrl;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;

  final TextStyle? labelStyle;
  final double? labelFontSize;
  final Color? labelColor;
  final FontWeight? labelFontWeight;
  final TextStyle? hintStyle;
  final double? hintFontSize;
  final Color? hintColor;
  final TextStyle? inputTextStyle;
  final double? fontSize;
  final Color? textColor;
  final FontWeight? fontWeight;
  final Color? cursorColor;
  final TextStyle? errorStyle;
  final double? errorFontSize;
  final Color? errorColor;
  final TextStyle? counterStyle;

  final Color? fillColor;
  final EdgeInsetsGeometry? contentPadding;
  final List<BoxShadow>? boxShadow;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final InputBorder? errorBorder;
  final InputBorder? border;
  final bool isDense;

  final bool enableShake;

  @override
  State<CustomTextField> createState() => CustomTextFieldState();
}

class CustomTextFieldState extends State<CustomTextField> with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void shake() {
    if (!mounted || _shakeController.isAnimating) return;
    if (widget.enableShake) {
      _shakeController.forward(from: 0);
      HapticFeedback.heavyImpact();
    }
  }

  InputBorder _getBorder(Color color, {double? width}) {
    final radius = widget.borderRadius ?? 16;
    final stroke = width ?? widget.borderWidth;

    switch (widget.borderType) {
      case CustomTextFormFieldBorder.none:
        return OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide.none);
      case CustomTextFormFieldBorder.underline:
        return UnderlineInputBorder(
          borderSide: BorderSide(color: color, width: stroke),
        );
      case CustomTextFormFieldBorder.outline:
        return OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: stroke),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // --- Suffix Icon Logic ---
    Widget? finalSuffixIcon;
    if (widget.isPassword) {
      finalSuffixIcon = IconButton(
        icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => _obscureText = !_obscureText),
        color: widget.obscureColor ?? colorScheme.onSecondary.withValues(alpha: .4),
      );
    } else if (widget.isDropdown) {
      finalSuffixIcon = Icon(Icons.keyboard_arrow_down_rounded, color: colorScheme.onSurface);
    } else {
      finalSuffixIcon = widget.suffixIcon;
    }

    // --- Input Formatters Logic ---
    final inputFormatters = <TextInputFormatter>[...(widget.inputFormatters ?? [])];
    if (widget.allowOnlySingleDecimalPoint) {
      inputFormatters.insert(0, FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')));
    }

    // --- Style Merging ---
    final effectiveLabelStyle = (widget.labelStyle ?? theme.textTheme.labelMedium!).copyWith(
      //fontSize: widget.labelFontSize?.sp(context),
      fontSize: widget.labelFontSize != null ? context.sp(widget.labelFontSize!) : null,
      color: widget.labelColor ?? colorScheme.onSurface.withValues(alpha: 0.7),
      fontWeight: widget.labelFontWeight ?? FontWeight.bold,
    );

    final effectiveInputStyle = (widget.inputTextStyle ?? theme.textTheme.bodyLarge!).copyWith(
      fontSize: widget.fontSize?.sp(context) ?? 16.sp(context),
      color: widget.textColor ?? colorScheme.onSecondary,
      fontWeight: widget.fontWeight ?? FontWeight.w400,
    );

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) => Transform.translate(offset: Offset(_shakeAnimation.value, 0), child: child),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.labelText != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(widget.labelText!, style: effectiveLabelStyle),
            ),
          ],
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius ?? 16.sp(context)),
              boxShadow:
                  widget.boxShadow ?? [if (widget.borderType == CustomTextFormFieldBorder.none) BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: TextFormField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              maxLength: widget.maxLength,
              autofocus: widget.autofocus,
              enabled: widget.enabled,
              expands: widget.expands,
              textCapitalization: widget.textCapitalization,
              validator: (v) {
                final error = widget.validator?.call(v);
                if (error != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => shake());
                }
                return error;
              },
              onChanged: widget.onChanged,
              keyboardType: widget.keyboardType,
              obscureText: widget.isPassword && _obscureText,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              onTapOutside: (event) {
                FocusManager.instance.primaryFocus?.unfocus();
                widget.onFocusChanged?.call();
              },
              // Multi-line behavior
              // minLines: widget.minLines ?? 1,
              // maxLines: widget.maxLines ?? (widget.keyboardType == TextInputType.multiline ? 4 : 1),
              minLines: widget.maxLines ?? 1,
              maxLines: widget.maxLines ?? 1,
              style: effectiveInputStyle,
              cursorColor: widget.cursorColor,
              inputFormatters: inputFormatters,

              textInputAction: widget.textInputAction ?? (widget.nextFocus != null ? TextInputAction.next : TextInputAction.done),

              onFieldSubmitted: (value) {
                widget.onFieldSubmitted?.call(value);
                if (widget.nextFocus != null) {
                  FocusScope.of(context).requestFocus(widget.nextFocus);
                } else {
                  if (widget.unfocusOnDone) widget.focusNode?.unfocus();
                  widget.onDoneKeyPressed?.call();
                }
              },

              decoration: InputDecoration(
                hintText: widget.hintText,
                hintMaxLines: widget.hintMaxLines ?? 1,
                hintStyle: (widget.hintStyle ?? const TextStyle()).copyWith(fontSize: widget.hintFontSize?.sp(context), color: widget.hintColor ?? theme.hintColor.withValues(alpha: 0.5)),
                errorStyle: widget.errorStyle ?? TextStyle(fontSize: 12.sp(context), color: Colors.red),
                fillColor: widget.fillColor ?? (widget.borderType == CustomTextFormFieldBorder.none ? Colors.white : Colors.transparent),
                filled: widget.fillColor != null || widget.borderType == CustomTextFormFieldBorder.none,
                isDense: widget.isDense,
                contentPadding: widget.contentPadding ?? const EdgeInsets.all(15),
                counterText: '',

                // Borders
                border: widget.border ?? _getBorder(widget.borderColor ?? theme.dividerColor),
                enabledBorder: widget.enabledBorder ?? _getBorder(widget.borderColor ?? theme.dividerColor.withValues(alpha: 0.1)),
                focusedBorder: widget.focusedBorder ?? _getBorder(widget.borderColor ?? theme.dividerColor.withValues(alpha: 0.1)),

                errorBorder: widget.errorBorder ?? _getBorder(Colors.red),

                prefixIcon: widget.prefixIcon,
                prefixText: widget.prefixText,
                suffixText: widget.suffixText,
                suffixIcon: finalSuffixIcon,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
