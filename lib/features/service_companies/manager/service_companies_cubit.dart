import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/company_model.dart';
import '../data/models/company_type.dart';
import '../data/repos/service_companies_repo.dart';
import 'service_companies_state.dart';

/// Insurance, Maintenance or Rescue company list.
class ServiceCompaniesCubit
    extends Cubit<ServiceCompaniesState<List<CompanyModel>>> {
  final ServiceCompaniesRepo _repo;
  ServiceCompaniesCubit(this._repo) : super(const ServiceCompaniesState.idle());

  Future<void> emitCompanies(CompanyType type) async {
    emit(const ServiceCompaniesState.loading());
    final result = await _repo.getCompanies(type);
    if (isClosed) return;
    result.when(
      success: (List<CompanyModel> companies) =>
          emit(ServiceCompaniesState.success(companies)),
      failure: (ApiErrorModel apiError) => emit(
        ServiceCompaniesState.failure(
          ApiNetworkExceptions.fromApiErrorModel(apiError),
        ),
      ),
    );
  }
}
