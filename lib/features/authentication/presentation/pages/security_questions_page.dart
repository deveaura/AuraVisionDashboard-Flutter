import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_input_decoration.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../data/models/security_questions/question_model.dart';
import '../cubit/security_questions/security_questions_cubit.dart';

class SecurityQuestionsPage extends StatefulWidget {
  const SecurityQuestionsPage({super.key});

  @override
  State<SecurityQuestionsPage> createState() => _SecurityQuestionsPageState();
}

class _SecurityQuestionsPageState extends State<SecurityQuestionsPage> {
  late final SecurityQuestionsCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<SecurityQuestionsCubit>(context);
    cubit.init(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            cubit.state.status == SecurityQuestionsStatus.error) {
          cubit.init(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.setupSecurityQuestions).tr(),
          centerTitle: true,
        ),
        body: SafeArea(
          child: BlocConsumer<SecurityQuestionsCubit, SecurityQuestionsState>(
            listener: (context, state) {
              if (state.status == SecurityQuestionsStatus.success) {
                context.goNamed(AppRoutes.home);
              } else if (state.status == SecurityQuestionsStatus.error) {
                AppToast.show(
                  context: context,
                  type: AppToastType.error,
                  description: state.message ?? '',
                );
              }
            },
            builder: (context, state) {
              if (state.status == SecurityQuestionsStatus.loadingQuestions) {
                return const LoadingDialog();
              }
              if (state.status == SecurityQuestionsStatus.error &&
                  state.questions.isEmpty) {
                return Center(
                  child: Text(state.message ?? AppStrings.errorOccurred).tr(),
                );
              }
              return _QuestionsForm();
            },
          ),
        ),
      ),
    );
  }
}

class _QuestionsForm extends StatelessWidget {
  const _QuestionsForm();

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<SecurityQuestionsCubit>(context);
    final state = context.watch<SecurityQuestionsCubit>().state;

    return Center(
      child: SizedBox(
        width: 400.w,
        child: SingleChildScrollView(
          child: FormBuilder(
            key: cubit.formKey,
            child: Column(
              children: [
                ...List.generate(3, (i) {
                  final idx = i + 1;
                  final selected = state.selectedQuestions[idx];
                  final pool =
                      state.questions
                          .where(
                            (q) =>
                                !state.selectedQuestions.values
                                    .where((s) => s != null)
                                    .contains(q) ||
                                q == selected,
                          )
                          .toList();

                  return _QuestionBlock(
                    index: idx,
                    pool: pool,
                    selected: selected,
                  );
                }),
                10.verticalSpace,
                CustomMaterialButton(
                  onPressed: () => cubit.submitAnswers(context),
                  height: 56,
                  borderRadius: 12.r,
                  label: AppStrings.submit,
                  labelStyle: AppStyles.f18w700,
                  isLoading:
                      state.status == SecurityQuestionsStatus.submittingAnswers,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionBlock extends StatelessWidget {
  final int index;
  final List<QuestionModel> pool;
  final QuestionModel? selected;

  const _QuestionBlock({
    required this.index,
    required this.pool,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SecurityQuestionsCubit>();

    return Container(
      padding: EdgeInsets.all(20.r),
      margin: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${AppStrings.question} $index', style: AppStyles.f16w600),
          8.verticalSpace,
          FormBuilderDropdown<QuestionModel>(
            name: 'question$index',
            initialValue: selected,
            hint: Text(AppStrings.selectQuestion).tr(),
            decoration: AppInputDecoration(context).copyWith(
              fillColor: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: 0.7),
            ),
            borderRadius: BorderRadius.circular(16.r),
            dropdownColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            items:
                pool
                    .map(
                      (q) =>
                          DropdownMenuItem(value: q, child: Text(q.question)),
                    )
                    .toList(),
            validator: FormBuilderValidators.required(
              errorText: AppStrings.errorEmpty.tr(),
            ),
            onChanged: (q) => cubit.selectQuestion(index, q),
          ),
          8.verticalSpace,
          CustomTextFormField(
            name: 'answer$index',
            label: AppStrings.answer,
            validator: FormBuilderValidators.required(
              errorText: AppStrings.errorEmpty.tr(),
            ),
            inputDecoration: AppInputDecoration(context).copyWith(
              hintText: AppStrings.answer.tr(),
              filled: false,
              border: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
