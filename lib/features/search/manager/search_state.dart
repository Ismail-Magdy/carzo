import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_state.freezed.dart';

@freezed
abstract class SearchState<T> with _$SearchState<T> {
  const factory SearchState.idle() = Idle<T>;

  const factory SearchState.loading() = Loading<T>;
  const factory SearchState.success(T data) = Success<T>;
  const factory SearchState.failure(ApiNetworkExceptions apiNetworkExceptions) =
      Failure<T>;
}
