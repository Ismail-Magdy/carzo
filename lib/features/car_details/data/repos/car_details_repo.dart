import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/car_details_model.dart';

class CarDetailsRepo {
  final ApiServices _apiServices;

  CarDetailsRepo(this._apiServices);

  Future<ApiResult<CarDetailsModel>> getCarDetails(String carId) async {
    try {
      final response = await _apiServices.getCarDetails(carId);
      return ApiResult.success(response);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
