import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_styles.dart';

class AppInputDecoration extends InputDecoration {
  AppInputDecoration(BuildContext context)
    : super(
        hintStyle: AppStyles.f18w400.copyWith(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        labelStyle: AppStyles.f18w400.copyWith(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 5.sp, vertical: 17.sp),
        border: UnderlineInputBorder(
          borderSide: BorderSide(
            width: 1.sp,
            color: Theme.of(
              context,
            ).colorScheme.surface.withValues(alpha: 0.25),
          ),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            width: 1.sp,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.25),
          ),
        ),
        errorStyle: AppStyles.errorStyle,
      );

  static InputDecorationTheme theme(
    BuildContext context,
  ) => InputDecorationTheme(
    hintStyle: AppStyles.f18w400.copyWith(
      color: Theme.of(context).colorScheme.onPrimaryContainer,
    ),
    labelStyle: AppStyles.f18w400.copyWith(
      color: Theme.of(context).colorScheme.onPrimaryContainer,
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 5.sp, vertical: 17.sp),
    border: UnderlineInputBorder(
      borderSide: BorderSide(
        width: 1.sp,
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.25),
      ),
    ),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        width: 1.sp,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.25),
      ),
    ),
    errorStyle: AppStyles.errorStyle,
  );
}
