import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/violation_model.dart';

part 'violation_details_state.dart';

class ViolationDetailsCubit extends Cubit<ViolationDetailsState> {
  ViolationDetailsCubit({required ViolationModel violation})
    : super(ViolationDetailsState(violation: violation));

  bool isViolationPending() {
    return state.violation.status == "pending";
  }
}
