class ApiUrls {
  // static const baseUrl = "http://127.0.0.1:8000";
  static const baseApiUrl = "https://auravision.deveaura.com";

  // Splash Screen
  static const serverUp = "/api/up";
  static const refreshToken = "/api/users/auth/refresh-token";

  // Login
  static const login = "/api/users/auth/login";

  // Registration
  static const register = "/api/users/auth/register";

  // Security questions
  static const getAllSecurityQuestions = "/api/security-questions";
  static const getAvailableSecurityQuestions =
      "/api/security-questions/available";
  static const getUserSecurityQuestions =
      "/api/users/auth/forget-password/security-questions";
  static const answerUserSecurityQuestions =
      "/api/users/auth/forget-password/answer-security-questions";

  // Settings
  static const logout = "/api/users/auth/logout";

  // Campus areas
  static const campusArea = "/api/users/auth/logout";

  // Cameras
  static const cameras = "/api/cameras";

  // Home page
  static const authorizePusher = "/broadcasting/auth";
  static const camerasByCampus = "/api/cameras/by-campus-area";
  static const userProfile = "/api/users/profiles";
  static const processedViolationsHistory =
      "/api/violations/processed-violations/history";

  // Notifications
  static const sendPersonalNotifications = "/api/notifications/personal";
  static const sendCampusNotifications = "/api/notifications/broadcasts";

  // Shared urls
  static const violations = "/api/violations";
}
