import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_styles.dart';

class CustomMaterialButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  final Color? fillColor;
  final Color? textColor;
  final BorderSide? borderSide;
  final TextStyle? labelStyle;
  final double? height, minWidth, borderRadius;
  final EdgeInsetsGeometry? padding;

  const CustomMaterialButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.isLoading = false,
    this.fillColor,
    this.textColor,
    this.borderSide,
    this.labelStyle,
    this.height,
    this.minWidth,
    this.borderRadius,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    // Determine colors and styles upfront for clarity
    final effectiveTextColor =
        textColor ?? Theme.of(context).colorScheme.onPrimary;
    final effectiveFillColor =
        fillColor ?? Theme.of(context).colorScheme.primary;
    final effectiveLabelStyle =
        labelStyle ?? AppStyles.f20w400.copyWith(color: effectiveTextColor);
    // Calculate a reasonable size for the indicator based on font size
    final indicatorSize =
        (effectiveLabelStyle.fontSize ?? 15.sp) *
        1.2; // Slightly larger than text height

    return MaterialButton(
      // Disable interaction when loading
      onPressed: isLoading ? null : onPressed,
      height: height ?? 52.sp,
      minWidth: minWidth,
      elevation: 0,
      focusElevation: 0,
      highlightElevation: 0,
      padding: padding ?? EdgeInsets.symmetric(horizontal: 18.sp),
      color: effectiveFillColor,
      // Provide a disabled color for the loading state
      disabledColor: effectiveFillColor.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 16.r),
        side: borderSide ?? BorderSide.none,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Text Widget: Always present for layout, but invisible when loading
          Opacity(
            opacity: isLoading ? 0 : 1,
            child: Text(label, style: effectiveLabelStyle).tr(),
          ),
          // Loading Indicator: Only visible when loading
          if (isLoading)
            SizedBox(
              width: indicatorSize,
              height: indicatorSize,
              child: CircularProgressIndicator(
                color: effectiveTextColor,
                strokeWidth: 2.sp,
              ),
            ),
        ],
      ),
    );
  }
}
