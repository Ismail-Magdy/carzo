import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/used_car_model.dart';

class UsedCarsRepo {
  final ApiServices _apiServices;

  UsedCarsRepo(this._apiServices);

  Future<ApiResult<List<UsedCarModel>>> getUsedCars() async {
    try {
      final response = await _apiServices.getUsedCars();
      return ApiResult.success(response);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
