import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/sell_personal_car_request.dart';
import '../data/repos/sell_car_repo.dart';
import 'sell_car_state.dart';

/// Submits the Sell Personal Car form.
class SellCarCubit extends Cubit<SellCarState<bool>> {
  final SellCarRepo _repo;
  SellCarCubit(this._repo) : super(const SellCarState.idle());

  Future<void> sellPersonalCar(SellPersonalCarRequest request) async {
    // Ignore a second tap while the first upload is running.
    if (state is Loading<bool>) return;

    emit(const SellCarState.loading());
    final result = await _repo.sellPersonalCar(request);
    if (isClosed) return;
    result.when(
      success: (bool sold) => emit(SellCarState.success(sold)),
      failure: (ApiErrorModel apiError) => emit(
        SellCarState.failure(ApiNetworkExceptions.fromApiErrorModel(apiError)),
      ),
    );
  }
}
