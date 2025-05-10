class ApiUrls {
  // static const baseUrl = "http://127.0.0.1:8000";
  static const baseApiUrl = "https://auravision.deveaura.com";

  // Splash Screen
  static const serverUp = "/api/up";
  static const refreshToken = "/api/users/auth/refresh-token";

  // Login page
  static const login = "/api/users/auth/login";
  static const sendFcmToken = "/api/users/auth/fcm-token";

  // Settings page
  static const logout = "/api/users/auth/logout";

  // Home page
  static const authorizePusher = "/broadcasting/auth";
  static const camerasByCampus = "/api/cameras/by-campus-area";
  static const userProfile = "/api/users/profiles";
  static const processedViolationsHistory =
      "/api/violations/processed-violations/history";

  // Notifications page
  static const personalNotifications = "/api/notifications/my-notifications";
  static const campusNotifications =
      "/api/notifications/my-campusArea-notifications";
  static String markNotificationAsRead(int id) =>
      "/api/notifications/$id/mark-as-read";

  // Shared urls
  static const violations = "/api/violations";
}
