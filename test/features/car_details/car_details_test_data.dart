import 'package:carzo/core/networking/api_error_model.dart';
import 'package:carzo/core/networking/api_result.dart';
import 'package:carzo/core/networking/api_services.dart';
import 'package:carzo/features/car_details/data/models/car_details_model.dart';
import 'package:carzo/features/car_details/data/repos/car_details_repo.dart';
import 'package:dio/dio.dart';

/// A new car as the design shows it (Two.pdf), using the same key style as
/// the existing car list responses.
const Map<String, dynamic> newCarJson = {
  'carId': 12,
  'carName': 'Tesla Model S',
  'description': null,
  'status': 'Available',
  'condition': 'New',
  'price': 3211000,
  'brandName': 'Tesla',
  'modelName': 'Model S',
  'manufactureYear': 2024,
  'litersPer100Km': 12.0,
  'transmissionType': 'Automatic',
  'engineCapacity': 0,
  'maxSpeed': 250,
  'carFuel': 'Electric',
  'originCountry': 'USA',
  'assemblyCountry': 'USA',
  'horsesNumber': 670,
  'seatsNumber': 5,
  'carAcceleration': 3.1,
  'drivetrain': 'AWD',
  'trunkCapacity': 793,
  'groundClearance': 140,
  'overallHeight': 1445,
  'overallLength': 4970,
  'totalWidth': 1964,
  'color': 'Red',
  'dealershipName': 'Four Brothers',
  'dealershipPhone': '+201119884000',
  'dealershipLocation': 'https://maps.app.goo.gl/6SJQndPZsFakWKtE9',
  'url': [],
};

/// A personal ad as the design shows it (Six.pdf).
const Map<String, dynamic> usedCarJson = {
  'carId': 30,
  'carName': 'Geely FJ Cruiser',
  'description': 'Geely 2024 26,000 km completely factory',
  'status': 'Available',
  'condition': 'Used',
  'price': 750000,
  'carBrand': 'Geely',
  'carModel': 'FJ Cruiser',
  'year': 2024,
  'kilometers': 26000,
  'transmission': 'Automatic',
  'fuelType': 'Petrol',
  'color': 'Red',
  'userName': 'ahmed_hany',
  'phoneNumber': '01119884000',
};

class FakeCarDetailsRepo extends CarDetailsRepo {
  FakeCarDetailsRepo(this.result) : super(ApiServices(Dio()));

  final ApiResult<CarDetailsModel> result;
  final List<String> requestedIds = [];

  @override
  Future<ApiResult<CarDetailsModel>> getCarDetails(
    String carId, {
    bool isAdvertisement = false,
  }) async {
    requestedIds.add(carId);
    return result;
  }
}

ApiResult<CarDetailsModel> successResult(Map<String, dynamic> json) =>
    ApiResult.success(CarDetailsModel.fromJson(json));

ApiResult<CarDetailsModel> failureResult(String message) =>
    ApiResult.failure(ApiErrorModel(message: message, statusCode: 500));
