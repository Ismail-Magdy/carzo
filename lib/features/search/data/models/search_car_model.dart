import 'package:carzo/features/car_brand/data/models/car_brand_model.dart';
import 'package:carzo/features/recommend_for_you/data/models/all_cars_model.dart';

/// A search result: the fields a car card needs, from either the all-cars
/// list (`Car/GetAllCars`) or a brand's list (`Car/GetAllCars/{brand}`).
class SearchCarModel {
  const SearchCarModel({
    this.carId,
    this.carName,
    this.status,
    this.condition,
    this.dealershipName,
    this.price,
    this.image,
  });

  final int? carId;
  final String? carName;

  /// `New` or `Used` (Car Details loads `Car/{status}/{id}`).
  final String? status;
  final String? condition;
  final String? dealershipName;
  final int? price;
  final String? image;

  factory SearchCarModel.fromAllCars(AllCarsModel car) => SearchCarModel(
    carId: car.carId,
    carName: car.carName,
    status: car.status,
    condition: car.condition,
    dealershipName: car.dealershipName,
    price: car.price,
    image: car.url?.map((u) => u.url).whereType<String>().firstOrNull,
  );

  factory SearchCarModel.fromCarBrand(CarBrandModel car) => SearchCarModel(
    carId: car.carId,
    carName: car.carName,
    status: car.status,
    condition: car.condition,
    dealershipName: car.dealershipName,
    price: car.price,
    image: car.url?.map((u) => u.url).whereType<String>().firstOrNull,
  );

  /// Case-insensitive match of [query] against the car or dealership name.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return (carName ?? '').toLowerCase().contains(q) ||
        (dealershipName ?? '').toLowerCase().contains(q);
  }
}
