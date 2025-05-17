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
import '../../data/models/security_questions/question_model.dart';
import '../cubit/security_questions/security_questions_cubit.dart';

part '../widgets/questions_form.dart';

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
    cubit.loadQuestions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                title: AppStrings.errorOccurred,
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
    );
  }
}
