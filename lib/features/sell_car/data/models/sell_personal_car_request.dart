import 'package:dio/dio.dart';

/// Body of `POST Advertisement/create` (multipart).
///
/// NOTE: the backend was unreachable while this was written, so the field
/// names are inferred from the form labels (Five.pdf). ASP.NET binds form
/// fields case-insensitively; adjust [fieldNames] once the API is known.
class SellPersonalCarRequest {
  const SellPersonalCarRequest({
    required this.brand,
    required this.model,
    required this.year,
    required this.kilometers,
    required this.transmissionType,
    required this.fuel,
    required this.color,
    required this.description,
    required this.price,
    required this.city,
    required this.location,
    required this.phoneNumber,
    required this.imagePaths,
  });

  final String brand;
  final String model;
  final int year;
  final int kilometers;
  final String transmissionType;
  final String fuel;
  final String color;
  final String description;
  final int price;
  final String city;
  final String location;
  final String phoneNumber;

  /// Local paths of the picked photos (1 to 5).
  final List<String> imagePaths;

  /// Form field name of the photos.
  static const String imagesField = "Images";

  /// Text fields as sent, keyed by form field name.
  Map<String, String> get fieldNames => {
    "Brand": brand,
    "Model": model,
    "Year": "$year",
    "Kilometers": "$kilometers",
    "TransmissionType": transmissionType,
    "Fuel": fuel,
    "Color": color,
    "Description": description,
    "Price": "$price",
    "City": city,
    "Location": location,
    "PhoneNumber": phoneNumber,
  };

  /// Builds the multipart body; the photos are read from disk.
  Future<FormData> toFormData() async {
    final images = [
      for (final path in imagePaths) await MultipartFile.fromFile(path),
    ];
    return FormData.fromMap({...fieldNames, imagesField: images});
  }
}
