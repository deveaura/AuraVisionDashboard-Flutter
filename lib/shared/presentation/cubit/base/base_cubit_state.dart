import 'package:equatable/equatable.dart';

abstract class BaseCubitState extends Equatable {
  const BaseCubitState();

  @override
  List<Object?> get props => throw UnimplementedError();
}

/// Represents a state where an asynchronous operation is in progress.
abstract class LoadingState extends BaseCubitState {
  const LoadingState();
}

/// Represents a state indicating the successful completion of an operation.
/// Might hold data resulting from the operation.
abstract class SuccessState extends BaseCubitState {
  const SuccessState();
}

/// Represents a state indicating an error occurred during an operation.
/// Typically holds an error message.
abstract class ErrorState extends BaseCubitState {
  final String? message;

  const ErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
