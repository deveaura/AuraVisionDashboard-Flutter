import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/violation_model.dart';
import '../../../data/repositories/violations_repository.dart';

part 'violation_details_state.dart';

class ViolationDetailsCubit extends Cubit<ViolationDetailsState> {
  ViolationDetailsCubit() : super(ViolationDetailsState());

  final _repository = ViolationsRepository();

  Future<void> init(BuildContext context, {required int violationId}) async {
    await _getViolationDetails(context, id: violationId);
  }

  Future<void> _getViolationDetails(
    BuildContext context, {
    required int id,
  }) async {
    emit(state.copyWith(status: ViolationStatus.loading));
    final result = await _repository.getViolation(id: id).run();
    result.fold(
      (failure) {
        final errorMessage = failure.resolve(context);
        emit(
          state.copyWith(
            status: ViolationStatus.error,
            errorMessage: errorMessage,
          ),
        );
      },
      (model) => emit(
        state.copyWith(status: ViolationStatus.success, violation: model),
      ),
    );
  }

  bool isViolationPending() {
    return state.violation!.status == "pending";
  }
}
