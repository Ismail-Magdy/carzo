import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'my_advertisements_state.freezed.dart';

@freezed
abstract class MyAdvertisementsState<T> with _$MyAdvertisementsState<T> {
  const factory MyAdvertisementsState.idle() = Idle<T>;

  const factory MyAdvertisementsState.loading() = Loading<T>;
  const factory MyAdvertisementsState.success(T data) = Success<T>;
  const factory MyAdvertisementsState.failure(
    ApiNetworkExceptions apiNetworkExceptions,
  ) = Failure<T>;
}
