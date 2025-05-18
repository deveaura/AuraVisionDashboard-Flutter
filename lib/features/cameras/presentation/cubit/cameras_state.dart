part of 'cameras_cubit.dart';

class CamerasState extends Equatable {
  final bool isLoading;
  final List<CameraModel> cameras;
  final int currentPage;
  final String? nextPageUrl;
  final String? errorMessage;
  final bool isEditing;

  const CamerasState({
    this.isLoading = false,
    this.cameras = const [],
    this.currentPage = 0,
    this.nextPageUrl,
    this.errorMessage,
    this.isEditing = false,
  });

  CamerasState copyWith({
    bool? isLoading,
    List<CameraModel>? cameras,
    int? currentPage,
    String? nextPageUrl,
    String? errorMessage,
    bool? isEditing,
  }) {
    return CamerasState(
      isLoading: isLoading ?? this.isLoading,
      cameras: cameras ?? this.cameras,
      currentPage: currentPage ?? this.currentPage,
      nextPageUrl: nextPageUrl,
      errorMessage: errorMessage,
      isEditing: isEditing ?? this.isEditing,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    cameras,
    currentPage,
    nextPageUrl,
    errorMessage,
    isEditing,
  ];
}
