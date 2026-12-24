import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/showroom_model.dart';
import '../data/repos/car_showrooms_repo.dart';
import 'car_showrooms_state.dart';

/// Car Showrooms list.
class CarShowroomsCubit extends Cubit<CarShowroomsState<List<ShowroomModel>>> {
  final CarShowroomsRepo _repo;
  CarShowroomsCubit(this._repo) : super(const CarShowroomsState.idle());

  Future<void> emitShowrooms() async {
    emit(const CarShowroomsState.loading());
    final result = await _repo.getShowrooms();
    if (isClosed) return;
    result.when(
      success: (List<ShowroomModel> showrooms) =>
          emit(CarShowroomsState.success(showrooms)),
      failure: (ApiErrorModel apiError) => emit(
        CarShowroomsState.failure(
          ApiNetworkExceptions.fromApiErrorModel(apiError),
        ),
      ),
    );
  }
}
