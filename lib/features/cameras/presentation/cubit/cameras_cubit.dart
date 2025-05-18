import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/camera_model.dart';

part 'cameras_state.dart';

class CamerasCubit extends Cubit<CamerasState> {
  CamerasCubit() : super(const CamerasState());
}
