import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/new_car_model.dart';

class NewCarsRepo {
  final ApiServices _apiServices;

  NewCarsRepo(this._apiServices);

  /// New cars of [brandName]; an empty name returns every brand. The API
  /// answers 404 ("No cars found with the given status and brand.") for a
  /// brand without new cars, which is an empty list here.
  Future<ApiResult<List<NewCarModel>>> getNewCars(String brandName) async {
    try {
      final response = await _apiServices.getNewCars(brandName);
      return ApiResult.success(response);
    } catch (error) {
      final failure = ApiNetworkExceptions.getDioException(error);
      if (failure.statusCode == 404) return const ApiResult.success([]);
      return ApiResult.failure(failure);
    }
  }
}
