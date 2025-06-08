part of '../pages/settings_page.dart';

class _CustomRadioListTile<T> extends StatelessWidget {
  final T value;
  final T groupValue;
  final String title;
  final void Function(T? value) onChanged;

  const _CustomRadioListTile({
    required this.value,
    required this.groupValue,
    required this.title,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      value: value,
      groupValue: groupValue,
      title:
          Text(
            title,
            style: AppStyles.f20w400.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).tr(),
      onChanged: onChanged,
    );
  }
}
