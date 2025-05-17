part of '../pages/security_questions_page.dart';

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
                  onPressed: cubit.submitAnswers,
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
