part of 'violation_details_cubit.dart';

final class ViolationDetailsState extends Equatable {
  final ViolationModel violation;

  const ViolationDetailsState({required this.violation});

  ViolationDetailsState copyWith({
    ViolationModel? violation,
    List<Uint8List>? images,
    String? errorMessage,
  }) {
    return ViolationDetailsState(violation: violation ?? this.violation);
  }

  @override
  List<Object?> get props => [violation];
}
