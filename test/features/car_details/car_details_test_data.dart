import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/data/repos/car_details_repo.dart';
import 'package:dio/dio.dart';

/// A new car as `GET Car/New/{id}` returns it (features nested under
/// `specifications`), with the values the design shows (Two.pdf).
const Map<String, dynamic> newCarJson = {
  'id': 12,
  'carName': 'Tesla Model S',
  'status': 'New',
  'price': 3211000,
  'condition': 'Available',
  'dealershipName': 'Four Brothers',
  'brand': 'Tesla',
  'model': 'Model S',
  'specifications': {
    'gears': 1,
    'year': 2024,
    'fuelEfficiency': 12.0,
    'topSpeed': 250,
    'originCountry': 'USA',
    'assemblyCountry': 'USA',
    'acceleration': 3.1,
    'length': 4970,
    'width': 1964,
    'height': 1445,
    'groundClearance': 140,
    'trunkSize': 793,
    'seats': 5,
    'drivetrain': 'AWD',
    'engineCapacity': 0,
    'fuel': 'Electric',
    'horsePower': 670,
    'transmission': 'Automatic',
    'color': 'Red',
  },
  'url': [],
  'phone': '+201119884000',
  'location': 'https://maps.app.goo.gl/6SJQndPZsFakWKtE9',
  'isInFav': false,
  'dealershipImg': null,
};

/// A personal ad as `GET Car/Used/{id}` returns it (Six.pdf): the short
/// feature list, the seller's user name and no dealership picture.
const Map<String, dynamic> usedCarJson = {
  'id': 30,
  'carName': 'Geely FJ Cruiser',
  'status': 'Used',
  'price': 750000,
  'condition': 'Available',
  'dealershipName': 'ahmed_hany',
  'brand': 'Geely',
  'model': 'FJ Cruiser',
  'specifications': {
    'fuel': 'Petrol',
    'transmission': 'Automatic',
    'color': 'Red',
    'year': 2024,
    'description': 'Geely 2024 26,000 km completely factory',
    'mileage': 26000,
  },
  'url': [],
  'phone': '01119884000',
  'location': null,
  'isInFav': false,
  'dealershipImg': null,
};

class FakeCarDetailsRepo extends CarDetailsRepo {
  FakeCarDetailsRepo(this.result) : super(ApiServices(Dio()));

  final ApiResult<CarDetailsModel> result;
  final List<String> requestedIds = [];
  final List<String> requestedStatuses = [];

  @override
  Future<ApiResult<CarDetailsModel>> getCarDetails(
    String carId, {
    String status = "New",
    bool isAdvertisement = false,
  }) async {
    requestedIds.add(carId);
    requestedStatuses.add(status);
    return result;
  }
}

ApiResult<CarDetailsModel> successResult(Map<String, dynamic> json) =>
    ApiResult.success(CarDetailsModel.fromJson(json));

ApiResult<CarDetailsModel> failureResult(String message) =>
    ApiResult.failure(ApiErrorModel(message: message, statusCode: 500));
