import '../../../../core/constants/app_strings.dart';

enum TimeFilterTypes {
  today(id: 0, name: AppStrings.today, value: "today"),
  thisWeek(id: 1, name: AppStrings.thisWeek, value: "week"),
  thisMonth(id: 2, name: AppStrings.thisMonth, value: "month");

  final int id;
  final String name, value;

  const TimeFilterTypes({
    required this.id,
    required this.name,
    required this.value,
  });
}
