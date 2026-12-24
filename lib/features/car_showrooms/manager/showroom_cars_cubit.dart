import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repos/car_showrooms_repo.dart';
import 'car_showrooms_state.dart';

/// Cars grid on Showroom Details.
class ShowroomCarsCubit extends Cubit<CarShowroomsState<List<AllCarsModel>>> {
  final CarShowroomsRepo _repo;
  ShowroomCarsCubit(this._repo) : super(const CarShowroomsState.idle());

  Future<void> emitShowroomCars(String? dealershipId) async {
    // Without an id there is nothing to ask for; show the empty state.
    if (dealershipId == null || dealershipId.isEmpty) {
      emit(const CarShowroomsState.success([]));
      return;
    }

    emit(const CarShowroomsState.loading());
    final result = await _repo.getShowroomCars(dealershipId);
    if (isClosed) return;
    result.when(
      success: (List<AllCarsModel> cars) =>
          emit(CarShowroomsState.success(cars)),
      failure: (ApiErrorModel apiError) => emit(
        CarShowroomsState.failure(
          ApiNetworkExceptions.fromApiErrorModel(apiError),
        ),
      ),
    );
  }
}
