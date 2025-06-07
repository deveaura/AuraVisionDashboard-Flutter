part of '../pages/users_page.dart';

class _SendNotificationDialog extends StatelessWidget {
  final UserModel user;

  _SendNotificationDialog({required this.user});

  final formKey = GlobalKey<FormBuilderState>();

  static Future<void> show(
    BuildContext context, {
    required UserModel user,
    required UsersCubit cubit,
  }) async {
    return await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: cubit,
            child: _SendNotificationDialog(user: user),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.sendNotification).tr(),
      content: SizedBox(
        width: 400.w,
        child: FormBuilder(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppStrings.sendNotificationTo} "${user.username}"',
                style: AppStyles.f14w400,
              ),
              30.verticalSpace,
              CustomTextFormField(
                label: AppStrings.title,
                labelMode: LabelMode.labelText,
                validator: FormBuilderValidators.required(),
              ),
              SizedBox(height: 16.h),
              CustomTextFormField(
                label: AppStrings.message,
                labelMode: LabelMode.labelText,
                validator: FormBuilderValidators.required(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel).tr(),
        ),
        BlocConsumer<UsersCubit, UsersState>(
          listener: (context, state) {
            if (state.status == UsersStatus.notificationSent) {
              AppToast.show(
                context: context,
                type: AppToastType.success,
                description: AppStrings.notificationSentSuccessfully,
              );
              Navigator.pop(context);
            }
          },
          builder: (context, state) {
            return CustomMaterialButton(
              label: AppStrings.send,
              onPressed: () {
                if (formKey.currentState?.saveAndValidate() ?? false) {
                  final values = formKey.currentState!.value;
                  context.read<UsersCubit>().sendUserNotification(
                    context,
                    userId: user.id,
                    title: values[AppStrings.title],
                    message: values[AppStrings.message],
                  );
                }
              },
              isLoading: state.status == UsersStatus.sendingNotification,
            );
          },
        ),
      ],
    );
  }
}
