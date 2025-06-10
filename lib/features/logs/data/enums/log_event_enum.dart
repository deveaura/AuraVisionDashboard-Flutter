enum LogEvent {
  sendBroadcastNotification(name: "Send Broadcast Notification"),
  userEnabled(name: "User Enabled"),
  userDisabled(name: "User Disabled"),
  changePassword(name: "Change Password"),
  violationDetected(name: "Violation Detected"),
  violationUpdated(name: "Violation Updated"),
  logout(name: "Logout"),
  login(name: "Login");

  final String name;

  const LogEvent({required this.name});
}
