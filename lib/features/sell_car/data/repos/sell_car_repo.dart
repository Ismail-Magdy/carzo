import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/sell_personal_car_request.dart';

class SellCarRepo {
  final ApiServices _apiServices;

  SellCarRepo(this._apiServices);

  /// Posts a personal car advertisement; succeeds with `true`.
  Future<ApiResult<bool>> sellPersonalCar(
    SellPersonalCarRequest request,
  ) async {
    try {
      await _apiServices.sellPersonalCar(await request.toFormData());
      return const ApiResult.success(true);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
