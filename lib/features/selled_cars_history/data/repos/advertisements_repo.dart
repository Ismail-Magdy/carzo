import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/advertisement_model.dart';

class AdvertisementsRepo {
  final ApiServices _apiServices;

  AdvertisementsRepo(this._apiServices);

  /// The logged-in user's advertisements. The API answers 404 ("No
  /// advertisements found for this user.") instead of an empty list.
  Future<ApiResult<List<AdvertisementModel>>> getMyAdvertisements() async {
    try {
      return ApiResult.success(await _apiServices.getMyAdvertisements());
    } catch (error) {
      final failure = ApiNetworkExceptions.getDioException(error);
      if (failure.statusCode == 404) return const ApiResult.success([]);
      return ApiResult.failure(failure);
    }
  }

  /// Deletes one advertisement; succeeds with `true`.
  Future<ApiResult<bool>> deleteAdvertisement(String id) async {
    try {
      await _apiServices.deleteAdvertisement(id);
      return const ApiResult.success(true);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
