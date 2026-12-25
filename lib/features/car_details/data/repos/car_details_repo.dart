import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/car_details_model.dart';

class CarDetailsRepo {
  final ApiServices _apiServices;

  CarDetailsRepo(this._apiServices);

  /// A car (`Car/{id}`), or a personal advertisement
  /// (`Advertisement/{id}`) when [isAdvertisement] is set.
  Future<ApiResult<CarDetailsModel>> getCarDetails(
    String carId, {
    bool isAdvertisement = false,
  }) async {
    try {
      final response = isAdvertisement
          ? await _apiServices.getAdvertisementDetails(carId)
          : await _apiServices.getCarDetails(carId);
      return ApiResult.success(response);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
