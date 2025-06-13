import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/cubit/user/user_cubit.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../../users/data/enums/user_role_enum.dart';
import '../../data/models/camera_model.dart';
import '../cubit/cameras_cubit.dart';
import '../widgets/delete_camera_dialog.dart';
import '../widgets/live_feed_dialog.dart';
import '../widgets/manage_camera_dialog.dart';

part '../widgets/camera_grid_item.dart';

class CamerasPage extends StatefulWidget {
  const CamerasPage({super.key});

  @override
  State<CamerasPage> createState() => _CamerasPageState();
}

class _CamerasPageState extends State<CamerasPage> {
  late final bool isAdmin;
  late final CamerasCubit _cubit;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _floorController = TextEditingController();

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<CamerasCubit>(context);

    final userCubit = BlocProvider.of<UserCubit>(context);
    isAdmin = userCubit.state.userModel!.roleId == UserRole.admin.id;
    _cubit.init(
      context,
      adminCampusAreaId:
          (isAdmin) ? userCubit.state.userModel!.campusAreaId : null,
    );

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _floorController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        _cubit.state.status != CamerasStatus.loadingMore &&
        _cubit.state.model?.nextPageUrl != null) {
      _cubit.fetchNextPage(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            (_cubit.state.status == CamerasStatus.error ||
                _cubit.state.campusAreasStatus == CampusAreasStatus.error)) {
          _cubit.init(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          surfaceTintColor: Theme.of(context).colorScheme.surface,
          elevation: 10,
          title: Padding(
            padding: EdgeInsetsDirectional.only(start: 40.w),
            child: Text(AppStrings.cameras, style: AppStyles.f20w700).tr(),
          ),
          actionsPadding: EdgeInsets.symmetric(
            horizontal: 80.w,
          ).copyWith(bottom: 5.h),
          actions: [
            _buildSearchField(context),
            10.horizontalSpace,
            _buildFloorField(context),
            if (!isAdmin) ...[
              10.horizontalSpace,
              _buildCampusAreaDropdown(),
              10.horizontalSpace,
              _buildEditModeToggleButton(),
              10.horizontalSpace,
              _buildAddCameraButton(context),
            ],
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: _buildCameraGrid()),
              if (_cubit.state.status == CamerasStatus.loadingMore)
                Padding(
                  padding: EdgeInsets.all(12.h),
                  child: const CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  SizedBox _buildSearchField(BuildContext context) {
    return SizedBox(
      width: 250.w,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            vertical: 15.sp,
            horizontal: 10.sp,
          ),
          hintText: AppStrings.search.tr(),
          prefixIcon: Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        ),
        onChanged: (value) {
          // Debounce search input
          if (_debounce?.isActive ?? false) _debounce!.cancel();
          _debounce = Timer(const Duration(milliseconds: 750), () {
            _cubit.fetchInitialCameras(
              context,
              campusAreaId: _cubit.state.selectedCampusArea!.id,
              search: value.trim(),
              floor: int.tryParse(_floorController.text),
            );
          });
        },
      ),
    );
  }

  SizedBox _buildFloorField(BuildContext context) {
    return SizedBox(
      width: 100.w,
      child: TextField(
        controller: _floorController,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            vertical: 15.sp,
            horizontal: 10.sp,
          ),
          hintText: AppStrings.floor.tr(),
          prefixIcon: Icon(Icons.layers),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        ),
        onChanged: (value) {
          // Debounce floor input
          if (_debounce?.isActive ?? false) _debounce!.cancel();
          _debounce = Timer(const Duration(milliseconds: 750), () {
            // On floor change, fetch cameras
            _cubit.fetchInitialCameras(
              context,
              campusAreaId: _cubit.state.selectedCampusArea!.id,
              search: _searchController.text.trim(),
              floor: int.tryParse(value),
            );
          });
        },
      ),
    );
  }

  Widget _buildCampusAreaDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: BlocBuilder<CamerasCubit, CamerasState>(
        buildWhen:
            (previous, current) =>
                previous.campusAreas != current.campusAreas ||
                previous.selectedCampusArea != current.selectedCampusArea,
        builder: (context, state) {
          if (state.campusAreasStatus == CampusAreasStatus.loading) {
            return Text(AppStrings.loadingCampusAreas);
          } else if (state.campusAreasStatus == CampusAreasStatus.error) {
            return Text(
              state.campusAreasMessage ?? AppStrings.errorOccurred,
            ).tr();
          }
          return DropdownButton<CampusAreaModel>(
            value: state.selectedCampusArea,
            items:
                state.campusAreas
                    .map(
                      (campus) => DropdownMenuItem(
                        value: campus,
                        child: Text(
                          campus.name,
                          style: AppStyles.f14w400.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    )
                    .toList(),
            onChanged: (campusArea) {
              if (campusArea != null) {
                _cubit.changeSelectedCampusArea(
                  context,
                  campusArea: campusArea,
                );
              }
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12.r),
          );
        },
      ),
    );
  }

  Widget _buildEditModeToggleButton() {
    return BlocBuilder<CamerasCubit, CamerasState>(
      builder: (context, state) {
        return IconButton(
          icon: Icon(
            state.isEditMode ? Icons.edit_off : Icons.edit,
            size: 20.sp,
          ),
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.primary,
            ),
          ),
          tooltip:
              state.isEditMode
                  ? AppStrings.exitEditMode
                  : AppStrings.enterEditMode,
          onPressed: _cubit.toggleEditMode,
        );
      },
    );
  }

  IconButton _buildAddCameraButton(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.add, size: 20.sp),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.primary,
        ),
      ),
      tooltip: AppStrings.addCamera,
      onPressed: () => ManageCameraDialog.show(context),
    );
  }

  Widget _buildCameraGrid() {
    return BlocConsumer<CamerasCubit, CamerasState>(
      listenWhen:
          (_, current) => [
            CamerasStatus.error,
            CamerasStatus.added,
            CamerasStatus.updated,
            CamerasStatus.deleted,
          ].contains(current.status),
      listener: (context, state) {
        if (state.status == CamerasStatus.error &&
            state.message != null &&
            state.message!.isNotEmpty) {
          AppToast.show(
            context: context,
            type: AppToastType.error,
            title: AppStrings.errorOccurred,
            description: state.message!,
          );
        } else if (state.status == CamerasStatus.added) {
          AppToast.show(
            context: context,
            type: AppToastType.success,
            description: AppStrings.cameraAdded,
          );
        } else if (state.status == CamerasStatus.updated) {
          AppToast.show(
            context: context,
            type: AppToastType.success,
            description: AppStrings.cameraUpdated,
          );
        } else if (state.status == CamerasStatus.deleted) {
          AppToast.show(
            context: context,
            type: AppToastType.success,
            description: AppStrings.cameraDeleted,
          );
        }
      },
      builder: (context, state) {
        if (state.status == CamerasStatus.loading ||
            state.campusAreasStatus == CampusAreasStatus.loading) {
          return LoadingDialog();
        }
        if (state.model?.cameras.isEmpty ?? true) {
          return Center(
            child:
                Text(AppStrings.noCamerasFound, style: AppStyles.f20w400).tr(),
          );
        }
        return CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(12.w),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 1.3,
                ),
                itemCount: state.model!.cameras.length,
                itemBuilder: (context, index) {
                  final camera = state.model!.cameras[index];
                  return _CameraGridItem(
                    camera: camera,
                    isEditMode: state.isEditMode,
                    onEdit:
                        () => ManageCameraDialog.show(
                          context,
                          cameraModel: camera,
                        ),
                    onDelete:
                        () => DeleteCameraDialog.show(
                          context,
                          cameraModel: camera,
                        ),
                  );
                },
              ),
            ),
            if (state.status == CamerasStatus.loadingMore)
              SliverPadding(
                padding: EdgeInsets.all(40.sp),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [LoadingDialog(size: 30.sp)],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
