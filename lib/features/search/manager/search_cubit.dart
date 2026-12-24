import 'package:carzo/core/helpers/car_brands.dart';
import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_network_exceptions.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/features/search/data/models/search_car_model.dart';
import 'package:carzo/features/search/data/repos/search_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'search_state.dart';

/// Search tab: a brand chip loads that brand's cars (cached per brand), and
/// the text query filters the loaded cars on the device.
///
/// Provided at the root route so the query and brand survive tab switches.
class SearchCubit extends Cubit<SearchState<List<SearchCarModel>>> {
  final SearchRepo _searchRepo;
  SearchCubit(this._searchRepo) : super(const SearchState.idle());

  String _query = "";
  String _brand = CarBrands.all;
  final Map<String, List<SearchCarModel>> _cache = {};

  String get query => _query;
  String get selectedBrand => _brand;

  /// Loads the cars of [brand] (from cache if already loaded).
  Future<void> selectBrand(String brand) async {
    _brand = brand;
    final cached = _cache[brand];
    if (cached != null) {
      _emitFiltered(cached);
      return;
    }

    emit(const SearchState.loading());
    final result = brand == CarBrands.all
        ? await _searchRepo.getAllCars()
        : await _searchRepo.getCarsByBrand(brand);

    // Ignore a slow response for a chip the user has already left.
    if (isClosed || brand != _brand) return;

    result.when(
      success: (List<SearchCarModel> cars) {
        _cache[brand] = cars;
        _emitFiltered(cars);
      },
      failure: (ApiErrorModel apiError) {
        emit(
          SearchState.failure(ApiNetworkExceptions.fromApiErrorModel(apiError)),
        );
      },
    );
  }

  /// Retries the selected brand after a failure.
  Future<void> retry() => selectBrand(_brand);

  /// Filters the loaded cars by [query] without a new request.
  void search(String query) {
    _query = query;
    final cars = _cache[_brand];
    if (cars != null) _emitFiltered(cars);
  }

  void _emitFiltered(List<SearchCarModel> cars) {
    emit(SearchState.success(cars.where((c) => c.matches(_query)).toList()));
  }
}
