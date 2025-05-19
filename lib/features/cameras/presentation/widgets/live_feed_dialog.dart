import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../data/models/camera_model.dart';

class LiveFeedDialog extends StatelessWidget {
  final CameraModel camera;
  const LiveFeedDialog({super.key, required this.camera});

  static Future<void> show(
    BuildContext context, {
    required CameraModel camera,
  }) async {
    await showDialog(
      context: context,
      builder: (context) => LiveFeedDialog(camera: camera),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cameraUrl = "https://${camera.ip}:${camera.port}/video";
    print(cameraUrl);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Container(
        padding: EdgeInsets.all(20.sp),
        width: MediaQuery.sizeOf(context).width * 0.6,
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(camera.name, style: AppStyles.f20w700).tr(),
            ),
            20.verticalSpace,
            Row(
              children: [
                Text("${AppStrings.description}:", style: AppStyles.f18w700),
                20.horizontalSpace,
                TextScroll(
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
              ],
            ),
            20.verticalSpace,
            Expanded(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Image.network(
                    cameraUrl,
                    fit: BoxFit.fitHeight,
                    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                    errorBuilder:
                        (_, __, ___) => SvgPicture.asset(
                          ScalableAsset.appLogoIcon,
                          height: 50.sp,
                          width: 50.sp,
                          fit: BoxFit.scaleDown,
                          colorFilter: ColorFilter.mode(
                            Theme.of(context).colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.5),
                            BlendMode.srcIn,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
