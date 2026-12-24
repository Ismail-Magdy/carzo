import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_companies_state.freezed.dart';

@freezed
abstract class ServiceCompaniesState<T> with _$ServiceCompaniesState<T> {
  const factory ServiceCompaniesState.idle() = Idle<T>;

  const factory ServiceCompaniesState.loading() = Loading<T>;
  const factory ServiceCompaniesState.success(T data) = Success<T>;
  const factory ServiceCompaniesState.failure(
    ApiNetworkExceptions apiNetworkExceptions,
  ) = Failure<T>;
}
