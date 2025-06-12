part of '../pages/violation_details_page.dart';

class _ViolationInfoRow extends StatelessWidget {
  final String title;
  final String value;
  final String asset;
  final VoidCallback? onValuePressed;

  const _ViolationInfoRow({
    required this.title,
    required this.value,
    required this.asset,
    this.onValuePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: 10.sp,
        // vertical: (onValuePressed == null) ? 10.sp : 0,
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 5.sp),
            child: SvgPicture.asset(
              asset,
              height: 20.sp,
              width: 20.sp,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.primary,
                BlendMode.srcIn,
              ),
            ),
          ),
          SizedBox(width: 14.sp),
          Expanded(
            flex: 4,
            child: Text(
              title,
              textAlign: TextAlign.start,
              style: AppStyles.f18w700.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child:
                (onValuePressed == null)
                    ? TextScroll(
                      value,
                      style: AppStyles.f18w400.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      textDirection: Directionality.of(context),
                      pauseBetween: const Duration(seconds: 2),
                      velocity: Velocity(pixelsPerSecond: Offset(45.sp, 0)),
                      intervalSpaces: 20,
                      fadedBorder: false,
                      fadedBorderWidth: 0.25,
                      fadeBorderSide:
                          context.locale == AppLocals.arabicLocal
                              ? FadeBorderSide.left
                              : FadeBorderSide.right,
                    )
                    : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: onValuePressed,
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        ),
                        child: Text(
                          value,
                          style: AppStyles.f18w700.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            shadows: [
                              Shadow(
                                offset: Offset(0, 4.sp),
                                blurRadius: 4.r,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
