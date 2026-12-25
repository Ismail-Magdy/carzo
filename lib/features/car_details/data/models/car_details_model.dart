import 'package:json_annotation/json_annotation.dart';

part 'car_details_model.g.dart';

/// Response of `GET Car/{id}`.
///
/// NOTE: the backend was unreachable while this was written, so the JSON keys
/// are inferred from the design (Two.pdf / Six.pdf). To stay robust until the
/// real shape is confirmed:
/// - every field is nullable and the UI shows "N/A" for missing values;
/// - each field accepts a few likely key names (see [_aliases]), and seller
///   fields may also be nested under `dealership` or `seller`;
/// - numbers and strings are both accepted and kept as display text.
/// Once the real response is known, trim [_aliases] to the actual keys.
@JsonSerializable(createToJson: false)
class CarDetailsModel {
  @JsonKey(readValue: _read, fromJson: _int)
  final int? carId;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? carName;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? description;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? status;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? condition;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? price;

  // Car Features
  @JsonKey(readValue: _read, fromJson: _text)
  final String? brand;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? model;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? manufactureYear;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? litersPer100Km;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? drivenKilometers;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? transmissionType;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? engineCapacity;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? maxSpeed;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? fuelType;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? originCountry;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? assemblyCountry;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? horsePower;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? seatsNumber;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? acceleration;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? drivetrain;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? trunkCapacity;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? groundClearance;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? overallHeight;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? overallLength;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? totalWidth;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? color;

  // Seller (dealership, or the user for personal ads)
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerName;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerLogo;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerPhone;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerWhatsApp;
  @JsonKey(readValue: _read, fromJson: _text)
  final String? sellerLocation;

  @JsonKey(readValue: _read, fromJson: _images)
  final List<String> images;

  const CarDetailsModel({
    this.carId,
    this.carName,
    this.description,
    this.status,
    this.condition,
    this.price,
    this.brand,
    this.model,
    this.manufactureYear,
    this.litersPer100Km,
    this.drivenKilometers,
    this.transmissionType,
    this.engineCapacity,
    this.maxSpeed,
    this.fuelType,
    this.originCountry,
    this.assemblyCountry,
    this.horsePower,
    this.seatsNumber,
    this.acceleration,
    this.drivetrain,
    this.trunkCapacity,
    this.groundClearance,
    this.overallHeight,
    this.overallLength,
    this.totalWidth,
    this.color,
    this.sellerName,
    this.sellerLogo,
    this.sellerPhone,
    this.sellerWhatsApp,
    this.sellerLocation,
    this.images = const [],
  });

  factory CarDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$CarDetailsModelFromJson(json);

  /// Used cars (personal ads) show the short feature list and the seller's
  /// initials instead of a dealership logo (Six.pdf).
  bool get isUsed => condition?.trim().toLowerCase() == 'used';

  /// Candidate JSON keys per field, most likely first.
  static const Map<String, List<String>> _aliases = {
    'carId': ['carId', 'id'],
    'carName': ['carName', 'name'],
    'description': ['description'],
    'status': ['status'],
    'condition': ['condition'],
    'price': ['price'],
    'brand': ['brandName', 'carBrand', 'brand'],
    'model': ['modelName', 'carModel', 'model'],
    'manufactureYear': ['manufactureYear', 'year', 'modelYear'],
    'litersPer100Km': ['litersPer100Km', 'liters', 'fuelConsumption'],
    'drivenKilometers': ['drivenKilometers', 'kilometers', 'mileage'],
    'transmissionType': ['transmissionType', 'transmission'],
    'engineCapacity': ['engineCapacity'],
    'maxSpeed': ['maxSpeed', 'topSpeed'],
    'fuelType': ['carFuel', 'fuelType', 'fuel'],
    'originCountry': ['originCountry', 'countryOfOrigin'],
    'assemblyCountry': ['assemblyCountry', 'countryOfAssembly'],
    'horsePower': ['horsesNumber', 'horsePower', 'horsepower'],
    'seatsNumber': ['seatsNumber', 'seatNumbers', 'seats'],
    'acceleration': ['carAcceleration', 'acceleration'],
    'drivetrain': ['drivetrain', 'driveTrain', 'traction'],
    'trunkCapacity': ['trunkCapacity'],
    'groundClearance': ['groundClearance'],
    'overallHeight': ['overallHeight', 'height'],
    'overallLength': ['overallLength', 'length'],
    'totalWidth': ['totalWidth', 'width'],
    'color': ['color', 'colour'],
    'sellerName': ['dealershipName', 'sellerName', 'userName', 'name'],
    'sellerLogo': ['dealershipLogo', 'logo', 'pictureUrl', 'imageUrl'],
    'sellerPhone': ['dealershipPhone', 'phoneNumber', 'phone'],
    'sellerWhatsApp': ['dealershipWhatsApp', 'whatsApp', 'whatsapp'],
    'sellerLocation': ['dealershipLocation', 'location', 'locationUrl'],
    'images': ['url', 'images', 'pictures', 'pictureUrls'],
  };

  static const Set<String> _sellerFields = {
    'sellerName',
    'sellerLogo',
    'sellerPhone',
    'sellerWhatsApp',
    'sellerLocation',
  };

  static Object? _read(Map json, String key) {
    final candidates = _aliases[key] ?? [key];
    // Seller fields: prefer a nested dealership/seller object, then the root.
    // ('name' only counts inside the nested object, never the car's name.)
    if (_sellerFields.contains(key)) {
      for (final nestedKey in const ['dealership', 'seller']) {
        final nested = json[nestedKey];
        if (nested is Map) {
          final value = _firstNonNull(nested, candidates);
          if (value != null) return value;
        }
      }
      return _firstNonNull(json, candidates.where((c) => c != 'name'));
    }
    return _firstNonNull(json, candidates);
  }

  static Object? _firstNonNull(Map json, Iterable<String> keys) {
    for (final k in keys) {
      final value = json[k];
      if (value != null) return value;
    }
    return null;
  }

  static String? _text(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  /// Accepts `[{"url": "..."}]` (as in the car lists) or `["..."]`.
  static List<String> _images(Object? value) {
    if (value is! List) return const [];
    return value
        .map((item) => item is Map ? item['url'] : item)
        .map(_text)
        .whereType<String>()
        .toList();
  }
}

/// Where Car Details loads from: a car, or one of the user's personal
/// advertisements (Selled Cars History). Passed as the route argument.
enum CarDetailsSource { car, advertisement }
