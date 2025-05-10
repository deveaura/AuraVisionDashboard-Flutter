import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_styles.dart';

class ErrorDialog extends StatelessWidget {
  final String title, description, actionButtonText;
  final VoidCallback onActionButtonPressed;
  const ErrorDialog({
    super.key,
    this.title = AppStrings.errorOccurred,
    required this.description,
    required this.actionButtonText,
    required this.onActionButtonPressed,
  });

  static Future<void> show(
    BuildContext context, {
    String title = AppStrings.errorOccurred,
    required String description,
    required String actionButtonText,
    required VoidCallback onActionButtonPressed,
  }) async {
    await showDialog(
      context: context,
      builder: (context) {
        return ErrorDialog(
          title: title,
          description: description,
          actionButtonText: actionButtonText,
          onActionButtonPressed: onActionButtonPressed,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      title:
          Text(
            title,
            style: AppStyles.f18w700.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).tr(),
      content:
          Text(
            description,
            style: AppStyles.f16w400.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).tr(),
      actions: [
        TextButton(
          onPressed: onActionButtonPressed,
          child:
              Text(
                actionButtonText,
                style: AppStyles.f16w400.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ).tr(),
        ),
      ],
    );
  }
}
