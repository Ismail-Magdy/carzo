import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';

import '../models/showroom_model.dart';

class CarShowroomsRepo {
  final ApiServices _apiServices;

  CarShowroomsRepo(this._apiServices);

  /// Every showroom (`Dealership/GetAllDealership`).
  Future<ApiResult<List<ShowroomModel>>> getShowrooms() async {
    try {
      return ApiResult.success(await _apiServices.getShowrooms());
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }

  /// Cars of one showroom (`Car/GetAllCars?dealershipId=`).
  Future<ApiResult<List<AllCarsModel>>> getShowroomCars(
    String dealershipId,
  ) async {
    try {
      return ApiResult.success(
        await _apiServices.getShowroomCars(dealershipId),
      );
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
