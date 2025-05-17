import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../models/security_questions/answer_model.dart';
import '../models/security_questions/security_questions_model.dart';

class SecurityQuestionsDatasource {
  Future<bool> checkSecurityQuestions() async {
    final result = await ApiService.get(
      url: ApiUrls.checkSecurityQuestions,
      authToken: (await getAuthTokens()).accessToken,
    );
    return result.data['success'];
  }

  Future<bool> setupSecurityQuestions(List<AnswerModel> answers) async {
    final result = await ApiService.post(
      url: ApiUrls.setupSecurityQuestions,
      authToken: (await getAuthTokens()).accessToken,
      data: {"questions": answers.map((answer) => answer.toMap()).toList()},
    );
    return result.data['success'];
  }

  ///
  /// This endpoint gets the security questions that admins can use to
  /// set up their account with.
  ///
  Future<SecurityQuestionsModel> getAvailableSecurityQuestions() async {
    final result = await ApiService.get(
      url: ApiUrls.getAvailableSecurityQuestions,
      authToken: (await getAuthTokens()).accessToken,
    );
    return SecurityQuestionsModel.fromMap(result.data);
  }

  Future<SecurityQuestionsModel> getUserSecurityQuestions(
    String username,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.getUserSecurityQuestions,
      data: {"username": username},
    );
    return SecurityQuestionsModel.fromMap(result.data);
  }

  Future<bool> answerUserSecurityQuestions(
    String username,
    String password,
    String passwordConfirmation,
    List<AnswerModel> answers,
  ) async {
    final result = await ApiService.post(
      url: ApiUrls.answerUserSecurityQuestions,
      data: {
        "username": username,
        "password": password,
        "password_confirmation": passwordConfirmation,
        "answers": answers.map((e) => e.toMap()).toList(),
      },
    );
    return result.data['success'];
  }
}
