import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/advertisement_model.dart';
import '../data/repos/advertisements_repo.dart';
import 'my_advertisements_state.dart';

/// Selled Cars History: the user's advertisements, and deleting them.
class MyAdvertisementsCubit
    extends Cubit<MyAdvertisementsState<List<AdvertisementModel>>> {
  final AdvertisementsRepo _repo;
  MyAdvertisementsCubit(this._repo) : super(const MyAdvertisementsState.idle());

  Future<void> emitMyAdvertisements() async {
    emit(const MyAdvertisementsState.loading());
    final result = await _repo.getMyAdvertisements();
    if (isClosed) return;
    result.when(
      success: (List<AdvertisementModel> ads) =>
          emit(MyAdvertisementsState.success(ads)),
      failure: (ApiErrorModel apiError) => emit(
        MyAdvertisementsState.failure(
          ApiNetworkExceptions.fromApiErrorModel(apiError),
        ),
      ),
    );
  }

  /// Deletes [ad] and drops it from the list. Returns the error message
  /// when it fails (the list is then left as it was), or null.
  Future<String?> deleteAdvertisement(AdvertisementModel ad) async {
    final id = ad.id;
    if (id == null) return "This advertisement can't be deleted.";

    final result = await _repo.deleteAdvertisement(id);
    if (isClosed) return null;
    return result.when(
      success: (_) {
        final ads = state.maybeWhen(
          success: (List<AdvertisementModel> ads) => ads,
          orElse: () => <AdvertisementModel>[],
        );
        emit(MyAdvertisementsState.success([...ads]..remove(ad)));
        return null;
      },
      failure: (ApiErrorModel apiError) =>
          ApiNetworkExceptions.fromApiErrorModel(apiError).message ??
          "Couldn't delete the advertisement, please try again.",
    );
  }
}
