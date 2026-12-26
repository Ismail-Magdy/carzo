import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/car_details_model.dart';

class CarDetailsRepo {
  final ApiServices _apiServices;

  CarDetailsRepo(this._apiServices);

  /// A car (`Car/{status}/{id}`, status `New` or `Used`), or a personal
  /// advertisement (`Advertisement/{id}`) when [isAdvertisement] is set.
  Future<ApiResult<CarDetailsModel>> getCarDetails(
    String carId, {
    String status = "New",
    bool isAdvertisement = false,
  }) async {
    try {
      final response = isAdvertisement
          ? await _apiServices.getAdvertisementDetails(carId)
          : await _apiServices.getCarDetails(_status(status), carId);
      return ApiResult.success(response);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }

  /// The API's path segment: `Used` for used cars, otherwise `New`.
  static String _status(String status) =>
      status.trim().toLowerCase() == "used" ? "Used" : "New";
}
