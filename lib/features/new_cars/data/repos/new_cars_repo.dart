import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/new_car_model.dart';

class NewCarsRepo {
  final ApiServices _apiServices;

  NewCarsRepo(this._apiServices);

  /// New cars of [brandName]; an empty name returns every brand.
  Future<ApiResult<List<NewCarModel>>> getNewCars(String brandName) async {
    try {
      final response = await _apiServices.getNewCars(brandName);
      return ApiResult.success(response);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
