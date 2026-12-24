import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'new_cars_state.freezed.dart';

@freezed
abstract class NewCarsState<T> with _$NewCarsState<T> {
  const factory NewCarsState.idle() = Idle<T>;

  const factory NewCarsState.loading() = Loading<T>;
  const factory NewCarsState.success(T data) = Success<T>;
  const factory NewCarsState.failure(
    ApiNetworkExceptions apiNetworkExceptions,
  ) = Failure<T>;
}
