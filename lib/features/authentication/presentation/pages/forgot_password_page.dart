import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../cubit/forgot_password/forgot_password_cubit.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final ForgotPasswordCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ForgotPasswordCubit>(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.forgotPassword).tr(),
        centerTitle: true,
      ),
      body: SafeArea(
        child: BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
          listenWhen:
              (_, current) => [
                ForgotPasswordStatus.error,
                ForgotPasswordStatus.success,
              ].contains(current.status),
          listener: (context, state) {
            if (state.status == ForgotPasswordStatus.success) {
              AppToast.show(
                context: context,
                type: AppToastType.success,
                description: AppStrings.passwordResetSuccess,
              );
              context.goNamed(AppRoutes.login);
            } else if (state.status == ForgotPasswordStatus.error &&
                state.message != null &&
                state.message!.isNotEmpty) {
              AppToast.show(
                context: context,
                type: AppToastType.error,
                description: state.message!,
              );
            }
          },
          builder: (context, state) {
            if (state.status == ForgotPasswordStatus.loadingQuestions) {
              return const LoadingDialog();
            }
            if (state.status == ForgotPasswordStatus.initial ||
                (state.status == ForgotPasswordStatus.error &&
                    state.questions.isEmpty)) {
              return _UsernameForm();
            }
            return _QuestionsForm(state: state);
          },
        ),
      ),
    );
  }
}

class _UsernameForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ForgotPasswordCubit>();
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 400.w),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              100.verticalSpace,
              Text(AppStrings.enterYourUserName, style: AppStyles.f20w400),
              50.verticalSpace,
              FormBuilder(
                key: cubit.formKey,
                child: CustomTextFormField(
                  label: AppStrings.username,
                  prefixIcon: ScalableAsset.person,
                  validator: FormBuilderValidators.required(
                    errorText: AppStrings.errorEmpty.tr(),
                  ),
                  onSubmitted: (value) => cubit.loadUserQuestions(context),
                ),
              ),
              20.verticalSpace,
              CustomMaterialButton(
                onPressed: () => cubit.loadUserQuestions(context),
                label: AppStrings.next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionsForm extends StatefulWidget {
  final ForgotPasswordState state;
  const _QuestionsForm({required this.state});

  @override
  State<_QuestionsForm> createState() => _QuestionsFormState();
}

class _QuestionsFormState extends State<_QuestionsForm> {
  // Create a FocusNode for each input.
  final List<FocusNode> _focusNodes = [];

  @override
  void initState() {
    super.initState();
    // For N security questions + 2 password fields:
    final count = widget.state.questions.length + 2;
    _focusNodes.addAll(List.generate(count, (_) => FocusNode()));
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ForgotPasswordCubit>();
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 100.w, vertical: 20.h),
        child: FormBuilder(
          key: cubit.formKey,
          // Isolate focus traversal to just these fields:
          child: FocusTraversalGroup(
            policy: ReadingOrderTraversalPolicy(),
            child: Row(
              children: [
                // security questions
                Expanded(
                  child: Column(
                    children: [
                      for (
                        var i = 0;
                        i < widget.state.questions.length;
                        i++
                      ) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.state.questions[i].question,
                            style: AppStyles.f16w600,
                          ),
                        ),
                        8.verticalSpace,
                        CustomTextFormField(
                          name: 'answer${i + 1}',
                          label: AppStrings.answer,
                          labelMode: LabelMode.labelText,
                          focusNode: _focusNodes[i], // ← attach node
                          textInputAction:
                              TextInputAction.next, // ← show “Next”
                          validator: FormBuilderValidators.minLength(3),
                          onSubmitted: (_) {
                            // 3. Request focus on the _next_ node explicitly
                            _focusNodes[i + 1].requestFocus();
                          },
                        ),
                        20.verticalSpace,
                      ],
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 50.w),
                  height: MediaQuery.sizeOf(context).height * 0.7,
                  child: VerticalDivider(
                    thickness: 2.sp,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      // new password
                      CustomTextFormField(
                        label: AppStrings.newPassword,
                        prefixIcon: ScalableAsset.lock,
                        obscureText: true,
                        focusNode: _focusNodes[widget.state.questions.length],
                        textInputAction: TextInputAction.next,
                        validator: passwordValidator,
                        onSubmitted: (_) {
                          _focusNodes[widget.state.questions.length + 1]
                              .requestFocus();
                        },
                      ),

                      20.verticalSpace,

                      // confirm password
                      CustomTextFormField(
                        label: AppStrings.confirmPassword,
                        prefixIcon: ScalableAsset.lock,
                        obscureText: true,
                        focusNode: _focusNodes.last,
                        textInputAction: TextInputAction.done,
                        validator: cubit.confirmPasswordValidator,
                        onSubmitted: (_) {
                          cubit.submitAnswers(context);
                        },
                      ),

                      40.verticalSpace,

                      CustomMaterialButton(
                        onPressed: () => cubit.submitAnswers(context),
                        label: AppStrings.resetPassword,
                        isLoading:
                            widget.state.status ==
                            ForgotPasswordStatus.submittingAnswers,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
