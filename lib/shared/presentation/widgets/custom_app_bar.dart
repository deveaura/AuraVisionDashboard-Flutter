import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_styles.dart';

class CustomAppBar extends StatelessWidget {
  final String title;

  const CustomAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60.sp,
      child: Row(
        children: [
          Expanded(
            child: Container(
              alignment: AlignmentDirectional.centerStart,
              margin: EdgeInsetsDirectional.only(start: 10.sp),
              child: IconButton(
                onPressed: () => context.pop(),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 30.sp,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child:
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppStyles.f25w700.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ).tr(),
          ),
          Spacer(),
        ],
      ),
    );
  }
}
