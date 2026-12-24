import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';

import '../models/company_model.dart';
import '../models/company_type.dart';

class ServiceCompaniesRepo {
  final ApiServices _apiServices;

  ServiceCompaniesRepo(this._apiServices);

  /// Companies of [type], each from its own endpoint.
  Future<ApiResult<List<CompanyModel>>> getCompanies(CompanyType type) async {
    try {
      final companies = switch (type) {
        .insurance => await _apiServices.getInsuranceCompanies(),
        .maintenance => await _apiServices.getMaintenanceCompanies(),
        .rescue => await _apiServices.getRescueCompanies(),
      };
      return ApiResult.success(companies);
    } catch (error) {
      return ApiResult.failure(ApiNetworkExceptions.getDioException(error));
    }
  }
}
