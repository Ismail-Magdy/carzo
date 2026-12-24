import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/search_car_model.dart';

class SearchRepo {
  final ApiServices _apiServices;

  SearchRepo(this._apiServices);

  /// Every car (`Car/GetAllCars`).
  Future<ApiResult<List<SearchCarModel>>> getAllCars() async {
    try {
      final response = await _apiServices.getAllCars();
      return ApiResult.success(
        response.map(SearchCarModel.fromAllCars).toList(),
      );
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }

  /// Cars of one brand (`Car/GetAllCars/{brandName}`).
  Future<ApiResult<List<SearchCarModel>>> getCarsByBrand(
    String brandName,
  ) async {
    try {
      final response = await _apiServices.getCarsByBrand(brandName);
      return ApiResult.success(
        response.map(SearchCarModel.fromCarBrand).toList(),
      );
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
