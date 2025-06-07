part of '../pages/campus_areas_page.dart';

class _SendBroadcastDialog extends StatelessWidget {
  final CampusAreaModel campus;

  _SendBroadcastDialog({required this.campus});

  final formKey = GlobalKey<FormBuilderState>();

  static Future<void> show(
    BuildContext context, {
    required CampusAreaModel campusArea,
    required CampusAreasCubit cubit,
  }) async {
    return await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: cubit,
            child: _SendBroadcastDialog(campus: campusArea),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.sendBroadcast).tr(),
      content: SizedBox(
        width: 400.w,
        child: FormBuilder(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppStrings.sendBroadcastTo} "${campus.name}"',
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
        BlocConsumer<CampusAreasCubit, CampusAreasState>(
          listener: (context, state) {
            if (state.status == CampusAreasStatus.broadcastSent) {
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
                  context.read<CampusAreasCubit>().sendCampusBroadcast(
                    context,
                    campusAreaId: campus.id,
                    title: values[AppStrings.title],
                    message: values[AppStrings.message],
                  );
                }
              },
              isLoading: state.status == CampusAreasStatus.sendingBroadcast,
            );
          },
        ),
      ],
    );
  }
}
