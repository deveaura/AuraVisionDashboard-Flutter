enum NotificationSound {
  defaultSound(value: "default"),
  specialSound(value: "special");

  final String value;

  const NotificationSound({required this.value});
}
