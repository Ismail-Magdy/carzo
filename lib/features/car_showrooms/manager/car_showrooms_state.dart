import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'car_showrooms_state.freezed.dart';

/// Shared by [CarShowroomsCubit] (showroom list) and [ShowroomCarsCubit]
/// (one showroom's cars).
@freezed
abstract class CarShowroomsState<T> with _$CarShowroomsState<T> {
  const factory CarShowroomsState.idle() = Idle<T>;

  const factory CarShowroomsState.loading() = Loading<T>;
  const factory CarShowroomsState.success(T data) = Success<T>;
  const factory CarShowroomsState.failure(
    ApiNetworkExceptions apiNetworkExceptions,
  ) = Failure<T>;
}
