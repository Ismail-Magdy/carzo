import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/data/repos/car_details_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'car_details_state.dart';

class CarDetailsCubit extends Cubit<CarDetailsState<CarDetailsModel>> {
  final CarDetailsRepo _carDetailsRepo;
  CarDetailsCubit(this._carDetailsRepo) : super(const CarDetailsState.idle());

  Future<void> emitCarDetails(
    String carId, {
    String status = "New",
    bool isAdvertisement = false,
  }) async {
    emit(const CarDetailsState.loading());
    final data = await _carDetailsRepo.getCarDetails(
      carId,
      status: status,
      isAdvertisement: isAdvertisement,
    );

    data.when(
      success: (CarDetailsModel carDetails) {
        emit(CarDetailsState.success(carDetails));
      },
      failure: (ApiErrorModel apiError) {
        emit(
          CarDetailsState.failure(
            ApiNetworkExceptions.fromApiErrorModel(apiError),
          ),
        );
      },
    );
  }
}
