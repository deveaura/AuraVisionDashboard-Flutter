import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/cubit/user/user_cubit.dart';
import '../../../../shared/presentation/widgets/fade_shader_mask.dart';
import '../../../../shared/presentation/widgets/image_viewer.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../../shared/presentation/widgets/custom_app_bar.dart';
import '../../../cameras/presentation/widgets/live_feed_dialog.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../../users/data/enums/user_role_enum.dart';
import '../../data/enums/violation_types_enum.dart';
import '../cubit/violation_details/violation_details_cubit.dart';
import '../cubit/violations/violations_cubit.dart';

part '../widgets/students_ids_carousel.dart';
part '../widgets/video_player.dart';
part '../widgets/violation_info_row.dart';

class ViolationDetailsPage extends StatefulWidget {
  static Future<void> show(
    BuildContext context, {
    required int violationId,
  }) async {
    return await showDialog(
      context: context,
      builder:
          (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (context) => ViolationDetailsCubit()),
              BlocProvider.value(value: BlocProvider.of<UserCubit>(context)),
              BlocProvider.value(
                value: BlocProvider.of<ViolationsCubit>(context),
              ),
            ],
            child: ViolationDetailsPage(violationId: violationId),
          ),
    );
  }

  final int violationId;
  const ViolationDetailsPage({super.key, required this.violationId});

  @override
  State<ViolationDetailsPage> createState() => _ViolationDetailsPageState();
}

class _ViolationDetailsPageState extends State<ViolationDetailsPage> {
  late final ViolationDetailsCubit cubit;
  late final UserCubit userCubit;

  bool isAdmin = true;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ViolationDetailsCubit>(context);
    userCubit = BlocProvider.of<UserCubit>(context);
    cubit.init(context, violationId: widget.violationId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            cubit.state.status == ViolationStatus.error) {
          cubit.init(context, violationId: widget.violationId);
        }
      },
      child: BlocConsumer<UserCubit, UserState>(
        listener: (context, state) {
          if (state.status == UserStatus.fetchedUserDetails) {
            setState(() {
              isAdmin = userCubit.state.userModel!.roleId == UserRole.admin.id;
            });
          }
        },
        builder: (context, userState) {
          return BlocBuilder<ViolationDetailsCubit, ViolationDetailsState>(
            builder: (context, violationState) {
              if (violationState.status == ViolationStatus.loading ||
                  userState.status == UserStatus.fetchingUserDetails) {
                return LoadingDialog();
              } else if (violationState.status == ViolationStatus.error ||
                  userState.status == UserStatus.fetchingError) {
                return Dialog(
                  child: Center(
                    child: Text(
                      AppStrings.failedFetchViolation,
                      style: AppStyles.f16w400.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              }
              final videoUrl = cubit.state.violation!.videoUrl;
              return Dialog(
                child: SizedBox(
                  width: (videoUrl == null) ? 600.w : null,
                  child: Column(
                    children: [
                      CustomAppBar(title: AppStrings.violationDetails),
                      5.verticalSpace,
                      Expanded(
                        child: Row(
                          children: [
                            if (videoUrl != null)
                              Expanded(
                                child: _VideoPlayer(
                                  url: "${ApiUrls.baseApiUrl}$videoUrl",
                                ),
                              ),
                            10.horizontalSpace,
                            Expanded(child: _buildDetailsScrollView()),
                          ],
                        ),
                      ),
                      20.verticalSpace,
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDetailsScrollView() {
    return BlocBuilder<ViolationDetailsCubit, ViolationDetailsState>(
      builder: (context, state) {
        return SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(start: 38.w, end: 5.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _violationTypeRow(state),
                    _violationPriorityRow(state),
                    _creationDataRow(state),
                    if (state.violation!.camera != null)
                      _violationLocationRow(state),
                    _violationStatusRow(state),
                    if (state.violation!.camera != null)
                      _surveillanceCameraRow(state, context),
                    if (state.violation!.user != null)
                      _affiliatedSecurityAgentRow(state, context),
                  ],
                ),
              ),
              _buildNotesField(context, state),
              15.verticalSpace,
              FadeShaderMask(
                scrollDirection: Axis.horizontal,
                tileMode: TileMode.mirror,
                stops: [0.95, 1.0],
                child: _StudentsIdsCarousel(),
              ),
              40.verticalSpace,
            ],
          ),
        );
      },
    );
  }

  _ViolationInfoRow _violationTypeRow(ViolationDetailsState state) {
    return _ViolationInfoRow(
      title: "${AppStrings.violation.tr()}:",
      value:
          ViolationTypes.values
              .firstWhere(
                (element) => element.id == state.violation!.violationTypeId,
              )
              .name
              .tr(),
      asset: ScalableAsset.banned,
    );
  }

  _ViolationInfoRow _violationPriorityRow(ViolationDetailsState state) {
    return _ViolationInfoRow(
      title: "${AppStrings.priority.tr()}:",
      value:
          ViolationTypes.values
              .firstWhere(
                (element) => element.id == state.violation!.violationTypeId,
              )
              .priority
              .name
              .tr(),
      asset: ScalableAsset.priority,
    );
  }

  _ViolationInfoRow _creationDataRow(ViolationDetailsState state) {
    return _ViolationInfoRow(
      title: "${AppStrings.date.tr()}:",
      value: formatDate(state.violation!.createdAt),
      asset: ScalableAsset.calender,
    );
  }

  _ViolationInfoRow _violationLocationRow(ViolationDetailsState state) {
    return _ViolationInfoRow(
      title: "${AppStrings.location.tr()}:",
      value: state.violation!.camera!.description,
      asset: ScalableAsset.location,
    );
  }

  _ViolationInfoRow _violationStatusRow(ViolationDetailsState state) {
    return _ViolationInfoRow(
      title: "${AppStrings.status.tr()}:",
      value: state.violation!.status.tr(),
      asset: ScalableAsset.statusBars,
    );
  }

  _ViolationInfoRow _surveillanceCameraRow(
    ViolationDetailsState state,
    BuildContext context,
  ) {
    return _ViolationInfoRow(
      title: "${AppStrings.camera.tr()}:",
      value: state.violation!.camera!.name,
      asset: ScalableAsset.surveillanceCamera,
      onValuePressed: () {
        LiveFeedDialog.show(context, camera: state.violation!.camera!);
      },
    );
  }

  _ViolationInfoRow _affiliatedSecurityAgentRow(
    ViolationDetailsState state,
    BuildContext context,
  ) {
    return _ViolationInfoRow(
      title: "${AppStrings.submittedBy.tr()}:",
      value: state.violation!.user!.username,
      asset: ScalableAsset.person,
      onValuePressed: () {
        if (isAdmin) return;
        context.pop();
        context.goNamed(
          AppRoutes.userDetails,
          queryParameters: {
            'mode': 'viewing',
            'user_id': '${state.violation!.user!.id}',
          },
        );
      },
    );
  }

  Widget _buildNotesField(BuildContext context, ViolationDetailsState state) {
    if (cubit.isViolationPending()) {
      return SizedBox();
    } else {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 38.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${AppStrings.notes.tr()}:",
              style: AppStyles.f20w400.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: Theme.of(context).colorScheme.primary,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              state.violation!.notes ?? AppStrings.noNotes.tr(),
              style: AppStyles.f16w400.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      );
    }
  }
}
