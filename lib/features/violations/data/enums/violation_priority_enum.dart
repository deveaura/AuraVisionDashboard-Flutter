import '../../../../core/constants/app_strings.dart';

enum ViolationPriority {
  low(name: AppStrings.priorityLow, value: "low"),
  medium(name: AppStrings.priorityMedium, value: "medium"),
  high(name: AppStrings.priorityHigh, value: "high"),
  veryHigh(name: AppStrings.priorityVeryHigh, value: "very-high");

  final String name;
  final String value;

  const ViolationPriority({required this.name, required this.value});
}
