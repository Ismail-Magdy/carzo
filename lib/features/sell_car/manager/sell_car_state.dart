import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sell_car_state.freezed.dart';

@freezed
abstract class SellCarState<T> with _$SellCarState<T> {
  const factory SellCarState.idle() = Idle<T>;

  const factory SellCarState.loading() = Loading<T>;
  const factory SellCarState.success(T data) = Success<T>;
  const factory SellCarState.failure(
    ApiNetworkExceptions apiNetworkExceptions,
  ) = Failure<T>;
}
