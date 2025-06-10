class ApiUrls {
  static const baseApiUrl = "https://auravision.deveaura.com";

  // Splash Screen
  static const serverUp = "/api/up";
  static const refreshToken = "/api/users/auth/refresh-token";

  // Login
  static const login = "/api/users/auth/login";

  // Security questions
  static const checkSecurityQuestions = "/api/security-questions/check";
  static const setupSecurityQuestions = "/api/security-questions/setup";
  static const getAvailableSecurityQuestions =
      "/api/security-questions/available";
  static const getUserSecurityQuestions =
      "/api/users/auth/forget-password/security-questions";
  static const answerUserSecurityQuestions =
      "/api/users/auth/forget-password/answer-security-questions";

  // Settings
  static const logout = "/api/users/auth/logout";
  static const changeMyPassword = "/api/users/password/update";

  // Campus areas
  static const campusArea = "/api/campusAreas";

  // Cameras
  static const cameras = "/api/cameras";
  static const camerasByCampus = "/api/cameras/by-campus-area";

  // Home
  static const authorizePusher = "/broadcasting/auth";

  // Users
  static const users = "/api/users";
  static const userProfile = "/api/users/profiles";
  static String updateProfileImage(int id) => "/api/users/profiles/$id/image";
  static String resetUserPassword(int id) => "/api/users/$id/password/reset";
  static String updateUserStatus(int id) => "/api/users/$id/status";

  // Notifications
  static const sendPersonalNotifications = "/api/notifications/personal";
  static const sendCampusNotifications = "/api/notifications/broadcasts";

  // Violations
  static const violations = "/api/violations";
  static String violationByID(int id) => "/api/violations/$id/violation";

  // Logs
  static const logs = "/api/logs";

  // Statistics
  static const statistics = "/api/statistics";
}
