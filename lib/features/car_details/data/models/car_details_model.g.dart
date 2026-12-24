// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'car_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CarDetailsModel _$CarDetailsModelFromJson(
  Map<String, dynamic> json,
) => CarDetailsModel(
  carId: CarDetailsModel._int(CarDetailsModel._read(json, 'carId')),
  carName: CarDetailsModel._text(CarDetailsModel._read(json, 'carName')),
  description: CarDetailsModel._text(
    CarDetailsModel._read(json, 'description'),
  ),
  status: CarDetailsModel._text(CarDetailsModel._read(json, 'status')),
  condition: CarDetailsModel._text(CarDetailsModel._read(json, 'condition')),
  price: CarDetailsModel._text(CarDetailsModel._read(json, 'price')),
  brand: CarDetailsModel._text(CarDetailsModel._read(json, 'brand')),
  model: CarDetailsModel._text(CarDetailsModel._read(json, 'model')),
  manufactureYear: CarDetailsModel._text(
    CarDetailsModel._read(json, 'manufactureYear'),
  ),
  litersPer100Km: CarDetailsModel._text(
    CarDetailsModel._read(json, 'litersPer100Km'),
  ),
  drivenKilometers: CarDetailsModel._text(
    CarDetailsModel._read(json, 'drivenKilometers'),
  ),
  transmissionType: CarDetailsModel._text(
    CarDetailsModel._read(json, 'transmissionType'),
  ),
  engineCapacity: CarDetailsModel._text(
    CarDetailsModel._read(json, 'engineCapacity'),
  ),
  maxSpeed: CarDetailsModel._text(CarDetailsModel._read(json, 'maxSpeed')),
  fuelType: CarDetailsModel._text(CarDetailsModel._read(json, 'fuelType')),
  originCountry: CarDetailsModel._text(
    CarDetailsModel._read(json, 'originCountry'),
  ),
  assemblyCountry: CarDetailsModel._text(
    CarDetailsModel._read(json, 'assemblyCountry'),
  ),
  horsePower: CarDetailsModel._text(CarDetailsModel._read(json, 'horsePower')),
  seatsNumber: CarDetailsModel._text(
    CarDetailsModel._read(json, 'seatsNumber'),
  ),
  acceleration: CarDetailsModel._text(
    CarDetailsModel._read(json, 'acceleration'),
  ),
  drivetrain: CarDetailsModel._text(CarDetailsModel._read(json, 'drivetrain')),
  trunkCapacity: CarDetailsModel._text(
    CarDetailsModel._read(json, 'trunkCapacity'),
  ),
  groundClearance: CarDetailsModel._text(
    CarDetailsModel._read(json, 'groundClearance'),
  ),
  overallHeight: CarDetailsModel._text(
    CarDetailsModel._read(json, 'overallHeight'),
  ),
  overallLength: CarDetailsModel._text(
    CarDetailsModel._read(json, 'overallLength'),
  ),
  totalWidth: CarDetailsModel._text(CarDetailsModel._read(json, 'totalWidth')),
  color: CarDetailsModel._text(CarDetailsModel._read(json, 'color')),
  sellerName: CarDetailsModel._text(CarDetailsModel._read(json, 'sellerName')),
  sellerLogo: CarDetailsModel._text(CarDetailsModel._read(json, 'sellerLogo')),
  sellerPhone: CarDetailsModel._text(
    CarDetailsModel._read(json, 'sellerPhone'),
  ),
  sellerWhatsApp: CarDetailsModel._text(
    CarDetailsModel._read(json, 'sellerWhatsApp'),
  ),
  sellerLocation: CarDetailsModel._text(
    CarDetailsModel._read(json, 'sellerLocation'),
  ),
  images: CarDetailsModel._read(json, 'images') == null
      ? const []
      : CarDetailsModel._images(CarDetailsModel._read(json, 'images')),
);
