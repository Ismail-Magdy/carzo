import 'package:carzo/core/helpers/car_brands.dart';
import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/features/new_cars/data/models/new_car_model.dart';
import 'package:carzo/features/new_cars/data/repos/new_cars_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'new_cars_state.dart';

class NewCarsCubit extends Cubit<NewCarsState<List<NewCarModel>>> {
  final NewCarsRepo _newCarsRepo;
  NewCarsCubit(this._newCarsRepo) : super(const NewCarsState.idle());

  /// Brand of the selected chip ([CarBrands.all] for every brand).
  String selectedBrand = CarBrands.all;

  Future<void> emitNewCars([String brand = CarBrands.all]) async {
    selectedBrand = brand;
    emit(const NewCarsState.loading());
    final data = await _newCarsRepo.getNewCars(
      brand == CarBrands.all ? "" : brand,
    );

    // Ignore a slow response for a chip the user has already left.
    if (isClosed || brand != selectedBrand) return;

    data.when(
      success: (List<NewCarModel> newCars) {
        emit(NewCarsState.success(newCars));
      },
      failure: (ApiErrorModel apiError) {
        emit(
          NewCarsState.failure(
            ApiNetworkExceptions.fromApiErrorModel(apiError),
          ),
        );
      },
    );
  }
}
