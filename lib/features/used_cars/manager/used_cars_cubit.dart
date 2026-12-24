import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/features/used_cars/data/models/used_car_model.dart';
import 'package:carzo/features/used_cars/data/repos/used_cars_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'used_cars_state.dart';

class UsedCarsCubit extends Cubit<UsedCarsState<List<UsedCarModel>>> {
  final UsedCarsRepo _usedCarsRepo;
  UsedCarsCubit(this._usedCarsRepo) : super(const UsedCarsState.idle());

  Future<void> emitUsedCars() async {
    emit(const UsedCarsState.loading());
    final data = await _usedCarsRepo.getUsedCars();
    if (isClosed) return;

    data.when(
      success: (List<UsedCarModel> usedCars) {
        emit(UsedCarsState.success(usedCars));
      },
      failure: (ApiErrorModel apiError) {
        emit(
          UsedCarsState.failure(
            ApiNetworkExceptions.fromApiErrorModel(apiError),
          ),
        );
      },
    );
  }
}
