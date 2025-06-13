part of '../pages/cameras_page.dart';

class _CameraGridItem extends StatelessWidget {
  final CameraModel camera;
  final bool isEditMode;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CameraGridItem({
    required this.camera,
    required this.isEditMode,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidget = Container(
      alignment: Alignment.center,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child:
          (camera.imageUrl != null && camera.imageUrl!.isNotEmpty)
              ? NetworkImagePreview(
                imageUrl: '${ApiUrls.baseApiUrl}${camera.imageUrl!}',
                width: double.infinity,
                fit: BoxFit.cover,
              )
              : SvgPicture.asset(
                ScalableAsset.appLogoIcon,
                height: 50.sp,
                width: 50.sp,
                colorFilter: ColorFilter.mode(
                  Theme.of(
                    context,
                  ).colorScheme.onPrimaryContainer.withValues(alpha: 0.5),
                  BlendMode.srcIn,
                ),
              ),
    );

    return Card(
      elevation: 3,
      clipBehavior: Clip.hardEdge,
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: InkWell(
        onTap: () => LiveFeedDialog.show(context, camera: camera),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(12.r),
                    ),
                    child: imageWidget,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.w),
                  child: Text(
                    camera.name,
                    style: AppStyles.f16w600.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: TextScroll(
                    camera.description,
                    style: AppStyles.f16w400.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    textDirection: Directionality.of(context),
                    pauseBetween: const Duration(seconds: 2),
                    velocity: Velocity(pixelsPerSecond: Offset(45.sp, 0)),
                    intervalSpaces: 20,
                    fadedBorder: true,
                    fadedBorderWidth: 0.025,
                    fadeBorderSide:
                        context.locale == AppLocals.arabicLocal
                            ? FadeBorderSide.left
                            : FadeBorderSide.right,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    "${AppStrings.floor} ${camera.floor}",
                    style: AppStyles.f14w400.copyWith(color: Colors.grey),
                  ),
                ),
                SizedBox(height: 8.h),
              ],
            ),
            if (isEditMode)
              Positioned(
                top: 6,
                right: 6,
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, size: 20.sp),
                      onPressed: onEdit,
                      tooltip: AppStrings.edit,
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        backgroundColor: WidgetStatePropertyAll(
                          Theme.of(context).colorScheme.surfaceContainerHigh,
                        ),
                      ),
                    ),
                    SizedBox(width: 5.sp),
                    IconButton(
                      icon: Icon(Icons.delete, size: 20.sp),
                      onPressed: onDelete,
                      tooltip: AppStrings.delete,
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        backgroundColor: WidgetStatePropertyAll(
                          Theme.of(context).colorScheme.surfaceContainerHigh,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
