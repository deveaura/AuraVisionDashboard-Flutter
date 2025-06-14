part of 'violation_details_cubit.dart';

enum ViolationStatus { initial, loading, success, error }

final class ViolationDetailsState extends Equatable {
  final ViolationStatus status;
  final ViolationModel? violation;
  final String? errorMessage;

  const ViolationDetailsState({
    this.status = ViolationStatus.initial,
    this.violation,
    this.errorMessage,
  });

  ViolationDetailsState copyWith({
    ViolationStatus? status,
    ViolationModel? violation,
    String? errorMessage,
  }) {
    return ViolationDetailsState(
      status: status ?? this.status,
      violation: violation ?? this.violation,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, violation, errorMessage];
}
