import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../campus_areas/data/models/campus_area_model.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../data/models/camera_model.dart';
import '../cubit/cameras_cubit.dart';
import '../widgets/live_feed_dialog.dart';

class CamerasPage extends StatefulWidget {
  const CamerasPage({super.key});

  @override
  State<CamerasPage> createState() => _CamerasPageState();
}

class _CamerasPageState extends State<CamerasPage> {
  late final CamerasCubit _cubit;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _floorController = TextEditingController();

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<CamerasCubit>(context);
    _cubit.init(context);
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
            SizedBox(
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
            ),
            10.horizontalSpace,
            SizedBox(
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
            ),
            10.horizontalSpace,
            _buildCampusAreaDropdown(),
            10.horizontalSpace,
            BlocBuilder<CamerasCubit, CamerasState>(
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
            ),
            10.horizontalSpace,
            IconButton(
              icon: Icon(Icons.add, size: 20.sp),
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
              tooltip: AppStrings.addCamera,
              onPressed: () => _showAddEditDialog(context),
            ),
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
                    onEdit: () => _showAddEditDialog(context, camera: camera),
                    onDelete: () => _showDeleteDialog(context, camera),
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

  Future<void> _showAddEditDialog(
    BuildContext context, {
    CameraModel? camera,
  }) async {
    final isEditing = camera != null;
    final formKey = GlobalKey<FormBuilderState>();
    final ipController = TextEditingController(text: camera?.ip ?? '');
    final portController = TextEditingController(text: camera?.port ?? '');
    final floorController = TextEditingController(text: camera?.floor ?? '');
    final descriptionController = TextEditingController(
      text: camera?.description ?? '',
    );
    Uint8List? pickedImage;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return BlocProvider.value(
          value: _cubit,
          child: AlertDialog(
            title:
                Text(
                  isEditing ? AppStrings.editCamera : AppStrings.addCamera,
                ).tr(),
            content: StatefulBuilder(
              builder:
                  (context, setState) => SizedBox(
                    width: 400.w,
                    child: SingleChildScrollView(
                      child: FormBuilder(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomTextFormField(
                              name: 'ip',
                              label: AppStrings.ipAddress,
                              controller: ipController,
                              validator: FormBuilderValidators.ip(),
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: 16.h),
                            CustomTextFormField(
                              name: 'port',
                              label: AppStrings.port,
                              controller: portController,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: FormBuilderValidators.portNumber(),
                              keyboardType: TextInputType.number,
                            ),
                            SizedBox(height: 16.h),
                            CustomTextFormField(
                              name: 'floor',
                              label: AppStrings.floor,
                              controller: floorController,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: FormBuilderValidators.required(
                                errorText: AppStrings.errorEmpty.tr(),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            CustomTextFormField(
                              name: 'description',
                              label: AppStrings.description,
                              controller: descriptionController,
                              maxLines: 3,
                              validator: FormBuilderValidators.required(
                                errorText: AppStrings.errorEmpty.tr(),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            TextButton.icon(
                              icon: const Icon(Icons.image),
                              label:
                                  Text(
                                    pickedImage == null
                                        ? AppStrings.pickImage
                                        : AppStrings.changeImage,
                                  ).tr(),
                              onPressed: () async {
                                final image = await ImagePicker().pickImage(
                                  source: ImageSource.gallery,
                                );
                                if (image != null) {
                                  pickedImage = await image.readAsBytes();
                                  setState(() {});
                                }
                              },
                            ),
                            if (pickedImage != null)
                              SizedBox(
                                height: 150.h,
                                child: Image.memory(
                                  pickedImage!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppStrings.cancel).tr(),
              ),
              BlocConsumer<CamerasCubit, CamerasState>(
                listener: (context, state) {
                  final success = [
                    CamerasStatus.added,
                    CamerasStatus.updated,
                  ].contains(state.status);

                  if (success) context.pop();
                },
                builder: (context, state) {
                  return CustomMaterialButton(
                    label: isEditing ? AppStrings.save : AppStrings.add,
                    isLoading: state.status == CamerasStatus.submitting,
                    onPressed: () {
                      if (formKey.currentState?.saveAndValidate() ?? false) {
                        final ip = ipController.text.trim();
                        final port = portController.text.trim();
                        final floor = floorController.text.trim();
                        final description = descriptionController.text.trim();
                        if (isEditing) {
                          final updated = camera.copyWith(
                            ip: ip,
                            port: port,
                            floor: floor,
                            description: description,
                          );
                          _cubit.updateCamera(context, camera: updated);
                          if (pickedImage != null) {
                            _cubit.updateCameraImage(
                              context,
                              camera: camera,
                              image: pickedImage!,
                            );
                          }
                        } else {
                          if (pickedImage == null) {
                            AppToast.show(
                              context: context,
                              type: AppToastType.error,
                              title: AppStrings.errorOccurred,
                              description: AppStrings.pleasePickImage,
                            );
                            return;
                          }
                          _cubit.addCamera(
                            context,
                            campusAreaId: _cubit.state.selectedCampusArea!.id,
                            ip: ip,
                            port: port,
                            floor: floor,
                            description: description,
                            image: pickedImage!,
                          );
                        }
                      }
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    CameraModel camera,
  ) async {
    await showDialog(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: _cubit,
          child: AlertDialog(
            title: Text(AppStrings.deleteCamera).tr(),
            content:
                Text('${AppStrings.deleteConfirmation} "${camera.name}"?').tr(),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppStrings.cancel).tr(),
              ),
              BlocConsumer<CamerasCubit, CamerasState>(
                listener: (context, state) {
                  if (state.status == CamerasStatus.deleted) context.pop();
                },
                builder: (context, state) {
                  return CustomMaterialButton(
                    label: AppStrings.delete,
                    onPressed:
                        () => _cubit.deleteCamera(context, cameraId: camera.id),
                    isLoading: state.status == CamerasStatus.submitting,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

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
