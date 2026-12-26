import 'package:dio/dio.dart';

/// Body of `POST Advertisement/create` (multipart), with the field names
/// from the API's Swagger. Required there: brand, model, Price,
/// ContactInfo, SellerEmail and TypeOfPlan. The API has no City field, so
/// city and location are sent together as Location.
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
    required this.sellerEmail,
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

  /// The logged-in user's e-mail (required by the API).
  final String sellerEmail;

  /// Local paths of the picked photos (1 to 5).
  final List<String> imagePaths;

  /// Form field name of the photos.
  static const String imagesField = "Image";

  /// The form has no plan picker; ads are listed on the weekly plan.
  static const String plan = "Weekly";

  /// Text fields as sent, keyed by form field name.
  Map<String, String> get fieldNames => {
    "brand": brand,
    "model": model,
    "ManufacturingYear": "$year",
    "Mileage": "$kilometers",
    "Transmission": transmissionType,
    "FuelType": fuel,
    "Color": color,
    "Description": description,
    "Price": "$price",
    "Location": [city, location].where((p) => p.isNotEmpty).join(" - "),
    "ContactInfo": phoneNumber,
    "SellerEmail": sellerEmail,
    "TypeOfPlan": plan,
    "PriceOfPlan": plan,
  };

  /// Builds the multipart body; the photos are read from disk.
  Future<FormData> toFormData() async {
    final images = [
      for (final path in imagePaths) await MultipartFile.fromFile(path),
    ];
    return FormData.fromMap({...fieldNames, imagesField: images});
  }
}
