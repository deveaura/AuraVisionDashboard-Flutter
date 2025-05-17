import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_styles.dart';

class AppInputDecoration extends InputDecoration {
  AppInputDecoration(BuildContext context)
    : super(
        contentPadding: EdgeInsets.symmetric(
          horizontal: 10.sp,
          vertical: 17.sp,
        ),
        hintStyle: AppStyles.f18w400.copyWith(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        labelStyle: AppStyles.f18w400.copyWith(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
          ),
        ),
        errorStyle: AppStyles.errorStyle,
      );
}
