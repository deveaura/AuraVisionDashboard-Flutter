import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_styles.dart';

class StatisticCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData? icon;

  const StatisticCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Icon(
                icon,
                size: 32.sp,
                color: Theme.of(context).colorScheme.primary,
              ),
            if (icon != null) SizedBox(height: 10.h),
            Text(title, style: AppStyles.f16w600, textAlign: TextAlign.center),
            SizedBox(height: 8.h),
            Text(
              value,
              style: AppStyles.f28w700.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
