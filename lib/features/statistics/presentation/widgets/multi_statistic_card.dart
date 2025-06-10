import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_styles.dart';

class MultiStatisticCard extends StatelessWidget {
  final String title;
  final List<StatItem> stats;

  const MultiStatisticCard({
    super.key,
    required this.title,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Text(title, style: AppStyles.f16w600),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children:
                  stats
                      .map(
                        (stat) => Expanded(
                          child: Column(
                            children: [
                              Text(
                                stat.title,
                                style: AppStyles.f14w500,
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                stat.value,
                                style: AppStyles.f20w700.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class StatItem {
  final String title;
  final String value;

  StatItem({required this.title, required this.value});
}
