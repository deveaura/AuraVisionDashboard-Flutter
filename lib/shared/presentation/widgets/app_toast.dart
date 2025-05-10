import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_styles.dart';

enum AppToastType { info, success, error }

class AppToast extends ToastificationItem {
  AppToast({required super.builder, required super.alignment});

  static ToastificationItem show({
    required BuildContext context,
    required AppToastType type,
    String? title,
    required String description,
  }) {
    return toastification.show(
      context: context,
      style: ToastificationStyle.fillColored,
      type: switch (type) {
        AppToastType.success => ToastificationType.success,
        AppToastType.info => ToastificationType.info,
        AppToastType.error => ToastificationType.error,
      },
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      title:
          Text(
            (title != null)
                ? title
                : (type == AppToastType.success)
                ? AppStrings.success
                : AppStrings.errorOccurred,
            style: AppStyles.f14w400.copyWith(color: Colors.white),
          ).tr(),
      description: Text(
        description,
        style: AppStyles.f16w400.copyWith(color: Colors.white),
      ),
      alignment: AlignmentDirectional.topEnd,
      animationDuration: const Duration(milliseconds: 500),
      autoCloseDuration: const Duration(seconds: 4),
      closeButton: const ToastCloseButton(showType: CloseButtonShowType.always),
      showProgressBar: true,
      pauseOnHover: true,
    );
  }
}
